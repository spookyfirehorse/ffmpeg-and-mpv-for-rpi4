#!/bin/bash

for file in "$@"; do
  [ -f "$file" ] || continue

  # Codec, Videohöhe und Pixel-Format sicher per CSV auslesen
  IFS=',' read -r codec height pix_fmt < <(ffprobe -v error -select_streams v:0 \
    -show_entries stream=codec_name,height,pix_fmt \
    -of csv=p=0 "$file")

  if [[ -z "$codec" || ! "$height" =~ ^[0-9]+$ ]]; then
    echo "Überspringe $file (kein gültiger Videostream gefunden)."
    continue
  fi

  decode_args=()
  vf_args=()

  # 1. Fall: 8-Bit HEVC und <= 1080p -> Exakter jc-kynesim Zero-Copy-Pfad
  if [ "$codec" = "hevc" ] && [ "$pix_fmt" = "yuv420p" ] && [ "$height" -le 1080 ]; then
    decode_args=(-no_cvt_hw -hwaccel drm -init_hw_device drm:,v4l2fmts=NC12 -c:v hevc)
    echo "Konvertiere Zero-Copy auf RPi 4: $file (${height}p, Quelle: $codec, 8-Bit)..."

  # 2. Fall: Übriges HEVC (> 1080p oder 10-Bit) -> Hardware-Decode + CPU-Filter
  elif [ "$codec" = "hevc" ]; then
    decode_args=(-hwaccel drm -hwaccel_device /dev/dri/renderD128 -c:v hevc)
    if [ "$height" -gt 1080 ]; then
      vf_args=(-vf "hwdownload,format=nv12,scale=-2:1080,format=yuv420p")
      echo "Konvertiere & skaliere auf RPi 4: $file (${height}p -> 1080p, Quelle: $codec, $pix_fmt)..."
    else
      vf_args=(-vf "hwdownload,format=nv12,format=yuv420p")
      echo "Konvertiere auf RPi 4: $file (${height}p, Quelle: $codec, $pix_fmt)..."
    fi

  # 3. Fall: H.264 & andere Codecs -> CPU-Decode (bei 8-Bit & <= 1080p ohne Filter)
  else
    if [ "$height" -gt 1080 ]; then
      vf_args=(-vf "scale=-2:1080,format=yuv420p")
      echo "Konvertiere & skaliere auf RPi 4: $file (${height}p -> 1080p, Quelle: $codec, $pix_fmt)..."
    elif [ "$pix_fmt" != "yuv420p" ]; then
      vf_args=(-vf "format=yuv420p")
      echo "Konvertiere auf RPi 4: $file (${height}p, Quelle: $codec, $pix_fmt)..."
    else
      echo "Konvertiere auf RPi 4: $file (${height}p, Quelle: $codec, 8-Bit)..."
    fi
  fi

  taskset -c 2,3 nice -n -11 ffmpeg -hide_banner -y \
    "${decode_args[@]}" -fflags +genpts -i "$file" \
    "${vf_args[@]}" \
    -metadata title="$(basename "$file")" \
    -map 0:v:0? -c:v h264_v4l2m2m -num_output_buffers 32 -num_capture_buffers 32 -flags +global_header -b:v 2.5M -maxrate 4M -bufsize 5M \
    -map 0:a? -c:a libfdk_aac -b:a 128k \
    -map 0:s? -c:s copy \
    -f matroska "${file%.*}_rpi4.mkv"
done
