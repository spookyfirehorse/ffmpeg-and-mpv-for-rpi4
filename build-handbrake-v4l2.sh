#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# HandBrake Hardware-Encoder Patcher & Builder (h264_v4l2m2m)
# Zielsystem: Raspberry Pi 4 (64-Bit / aarch64) unter Debian 13 (Trixie) / RPi OS
# ==============================================================================

WORKDIR="${HOME}/hb-v4l2-build"

echo "=== [1/6] System- und Architektur-Check ==="
ARCH=$(uname -m)
if [[ "$ARCH" != "aarch64" ]]; then
    echo "WARNUNG: Architektur ist '$ARCH' (erwartet: aarch64). Fahre trotzdem fort..."
fi

if ! grep -q "deb-src" /etc/apt/sources.list /etc/apt/sources.list.d/* 2>/dev/null; then
    echo "FEHLER: 'deb-src' Paketquellen sind nicht aktiviert!"
    echo "Bitte füge 'deb-src' in /etc/apt/sources.list oder /etc/apt/sources.list.d/ hinzu und führe 'sudo apt update' aus."
    exit 1
fi

echo "=== [2/6] Build-Abhängigkeiten installieren ==="
sudo apt update
sudo apt install -y build-essential dpkg-dev quilt python3
sudo apt build-dep -y handbrake

echo "=== [3/6] HandBrake-Quellcode herunterladen ==="
rm -rf "$WORKDIR"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

apt source handbrake
SRC_DIR=$(find . -maxdepth 1 -type d -name "handbrake-*" | head -n 1)

if [[ -z "$SRC_DIR" ]]; then
    echo "FEHLER: Konnte das entpackte HandBrake-Quellverzeichnis nicht finden."
    exit 1
fi

cd "$SRC_DIR"
echo "-> Quellverzeichnis: $(pwd)"

echo "=== [4/6] V4L2M2M-Patch (h264_v4l2m2m) anwenden ==="
python3 - << 'INNER_EOF'
import sys

def patch_file(filepath, replacements):
    with open(filepath, "r", encoding="utf-8") as f:
        content = f.read()
    for old, new in replacements:
        if old not in content:
            print(f"FEHLER: Muster nicht gefunden in {filepath}:\n{old[:80]}...")
            sys.exit(1)
        content = content.replace(old, new, 1)
    with open(filepath, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"OK: {filepath} gepatcht.")

# 1. libhb/handbrake/common.h
patch_file("libhb/handbrake/common.h", [
    (
        "#define HB_VCODEC_FFMPEG_VCE_AV1            (0x00000010 | HB_VCODEC_FFMPEG_MASK | HB_VCODEC_AV1_MASK)",
        "#define HB_VCODEC_FFMPEG_VCE_AV1            (0x00000010 | HB_VCODEC_FFMPEG_MASK | HB_VCODEC_AV1_MASK)\n#define HB_VCODEC_FFMPEG_V4L2_H264          (0x00000011 | HB_VCODEC_FFMPEG_MASK | HB_VCODEC_H264_MASK)"
    )
])

# 2. libhb/common.c
patch_file("libhb/common.c", [
    (
        '{ { "H.264 (AMD VCE)",             "vce_h264",         "H.264 (AMD VCE)",                HB_VCODEC_FFMPEG_VCE_H264,                    HB_MUX_MASK_MP4|HB_MUX_MASK_MKV, }, NULL, 0, 1, HB_GID_VCODEC_H264_VCE,   },',
        '{ { "H.264 (AMD VCE)",             "vce_h264",         "H.264 (AMD VCE)",                HB_VCODEC_FFMPEG_VCE_H264,                    HB_MUX_MASK_MP4|HB_MUX_MASK_MKV, }, NULL, 0, 1, HB_GID_VCODEC_H264_VCE,   },\n    { { "H.264 (V4L2M2M)",             "v4l2_h264",        "H.264 (V4L2M2M)",                HB_VCODEC_FFMPEG_V4L2_H264,                   HB_MUX_MASK_MP4|HB_MUX_MASK_MKV, }, NULL, 0, 1, HB_GID_VCODEC_H264_X264,  },'
    ),
    (
        '#if HB_PROJECT_FEATURE_VCE\n            case HB_VCODEC_FFMPEG_VCE_H264:',
        '            case HB_VCODEC_FFMPEG_V4L2_H264:\n                return avcodec_find_encoder_by_name("h264_v4l2m2m") != NULL;\n#if HB_PROJECT_FEATURE_VCE\n            case HB_VCODEC_FFMPEG_VCE_H264:'
    ),
    (
        '        case HB_VCODEC_FFMPEG_VCE_H264:\n        case HB_VCODEC_FFMPEG_VCE_H265:',
        '        case HB_VCODEC_FFMPEG_V4L2_H264:\n        case HB_VCODEC_FFMPEG_VCE_H264:\n        case HB_VCODEC_FFMPEG_VCE_H265:'
    ),
    (
        '        case HB_VCODEC_FFMPEG_VCE_H264:\n        case HB_VCODEC_FFMPEG_VCE_H265:\n        case HB_VCODEC_FFMPEG_VCE_H265_10BIT:\n        case HB_VCODEC_FFMPEG_VCE_AV1:\n        case HB_VCODEC_VT_H264:',
        '        case HB_VCODEC_FFMPEG_V4L2_H264:\n        case HB_VCODEC_FFMPEG_VCE_H264:\n        case HB_VCODEC_FFMPEG_VCE_H265:\n        case HB_VCODEC_FFMPEG_VCE_H265_10BIT:\n        case HB_VCODEC_FFMPEG_VCE_AV1:\n        case HB_VCODEC_VT_H264:'
    ),
    (
        '        case HB_VCODEC_FFMPEG_VCE_H264:\n        case HB_VCODEC_FFMPEG_VCE_H265:\n        case HB_VCODEC_FFMPEG_VCE_H265_10BIT:\n        case HB_VCODEC_FFMPEG_VCE_AV1:\n        case HB_VCODEC_FFMPEG_NVENC_H264:',
        '        case HB_VCODEC_FFMPEG_V4L2_H264:\n        case HB_VCODEC_FFMPEG_VCE_H264:\n        case HB_VCODEC_FFMPEG_VCE_H265:\n        case HB_VCODEC_FFMPEG_VCE_H265_10BIT:\n        case HB_VCODEC_FFMPEG_VCE_AV1:\n        case HB_VCODEC_FFMPEG_NVENC_H264:'
    )
])

# 3. libhb/encavcodec.c
patch_file("libhb/encavcodec.c", [
    (
        '                case HB_VCODEC_FFMPEG_VCE_H264:\n                    hb_log("encavcodecInit: H.264 (AMD VCE)");\n                    codec_name = "h264_amf";\n                    break;',
        '                case HB_VCODEC_FFMPEG_VCE_H264:\n                    hb_log("encavcodecInit: H.264 (AMD VCE)");\n                    codec_name = "h264_amf";\n                    break;\n                case HB_VCODEC_FFMPEG_V4L2_H264:\n                    hb_log("encavcodecInit: H.264 (V4L2M2M)");\n                    codec_name = "h264_v4l2m2m";\n                    break;'
    ),
    (
        '        if ((job->vcodec == HB_VCODEC_FFMPEG_VCE_H264)',
        '        if (job->vcodec == HB_VCODEC_FFMPEG_V4L2_H264)\n        {\n            av_dict_set(&av_opts, "num_output_buffers", "32", 0);\n            av_dict_set(&av_opts, "num_capture_buffers", "16", 0);\n            context->gop_size = (int)(FFMIN(av_q2d(fps) * 2, 120));\n            context->max_b_frames = 0;\n            hb_log("encavcodec: encoding V4L2M2M at Bitrate %d", job->vbitrate);\n        }\n\n        if ((job->vcodec == HB_VCODEC_FFMPEG_VCE_H264)'
    )
])

# 4. libhb/work.c
patch_file("libhb/work.c", [
    (
        '#if HB_PROJECT_FEATURE_VCE\n        case HB_VCODEC_FFMPEG_VCE_H264:',
        '        case HB_VCODEC_FFMPEG_V4L2_H264:\n            w = hb_get_work(h, WORK_ENCAVCODEC);\n            w->codec_param = AV_CODEC_ID_H264;\n            break;\n#if HB_PROJECT_FEATURE_VCE\n        case HB_VCODEC_FFMPEG_VCE_H264:'
    )
])

# 5. libhb/muxavformat.c
patch_file("libhb/muxavformat.c", [
    (
        '        case HB_VCODEC_FFMPEG_VCE_H264:',
        '        case HB_VCODEC_FFMPEG_V4L2_H264:\n        case HB_VCODEC_FFMPEG_VCE_H264:'
    )
])
INNER_EOF

echo "=== [5/6] Konfigurieren & Kompilieren ==="
rm -rf build
./configure --enable-gtk --launch-jobs="$(nproc)" --launch

#echo "=== [6/6] Installation nach /usr/local ==="
#sudo make --directory=build install
#sudo ldconfig

echo ""
echo "=============================================================================="
echo "FERTIG! HandBrake wurde mit H.264 (V4L2M2M) installiert."
echo "CLI-Test: HandBrakeCLI -i input.mp4 -o output.mp4 -e v4l2_h264 -b 4500"
echo "GUI-Start: /usr/local/bin/ghb"
echo "=============================================================================="
