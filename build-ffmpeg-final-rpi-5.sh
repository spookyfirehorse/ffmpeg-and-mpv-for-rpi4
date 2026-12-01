# pi 5



cat << 'EOF' > bin/build-ffmpeg-final-rpi-5.sh
#!/bin/bash
# FFmpeg Build-Skript für RPi5 (Ultra-Minimal / Vulkan & V4L2)

# Alte Quellen entfernen
sudo rm -rf ~/rpi-ffmpeg

# Repository klonen
git clone -b test/7.1.5/main --depth 1 https://github.com/jc-kynesim/rpi-ffmpeg.git ~/rpi-ffmpeg
cd ~/rpi-ffmpeg || exit

PKG_CONFIG_PATH="/usr/lib/aarch64-linux-gnu/pkgconfig" \
./configure \
  --prefix=/usr \
  --libdir=/usr/lib/aarch64-linux-gnu \
  --incdir=/usr/include/aarch64-linux-gnu \
  --extra-version=ultra-pi5 \
  --arch=aarch64 --target-os=linux --cpu=cortex-a76 \
  --extra-cflags='-I/usr/include/libdrm -I/usr/include/gbm -I/usr/include/vulkan -mcpu=cortex-a76+crypto -Ofast -fomit-frame-pointer -falign-functions=32 -falign-loops=32 -mlow-precision-div -pipe -ftree-vectorize  -fno-semantic-interposition -Wno-stringop-overflow' \
  --extra-ldflags='-L/usr/lib/aarch64-linux-gnu -lgbm -ldrm -Wl,-O3 -Wl,--hash-style=gnu -Wl,--as-needed -Ofast -latomic ' \
  --extra-libs='-Wl,--start-group -lshaderc_combined -lglslang -lMachineIndependent -lGenericCodeGen -lSPIRV -lSPIRV-Tools-opt -lSPIRV-Tools -Wl,--end-group -lplacebo -lvulkan -lgbm -ldrm -lepoxy -lEGL -lGLESv2 -lfftw3 -lgnutls -lxml2 -lfdk-aac -lmp3lame -lFLAC -lopus -lass -lsoxr -lz -lsrt -ldvdnav -lstdc++ -lpthread -lm -lrt -ldl' \
  --disable-everything --disable-hwaccels --enable-libdvdnav --enable-libdvdread \
 --enable-ffmpeg --enable-ffprobe --enable-ffplay --disable-sdl2 --enable-shared --disable-static --disable-debug --enable-stripping --enable-hardcoded-tables --enable-pic --enable-pthreads --enable-gpl --enable-version3 --enable-nonfree --enable-lto --enable-avcodec --enable-avformat --enable-avfilter --enable-swresample --enable-swscale --enable-avdevice \
 --enable-libxml2 --enable-v4l2-m2m --enable-v4l2-request --enable-sand --enable-libdrm --enable-epoxy --enable-libudev --enable-vout-egl --enable-vout-drm --enable-opengl --enable-vulkan --enable-libshaderc --enable-libplacebo \
 --enable-hwaccel=hevc_v4l2request  \
 --enable-libass --enable-libfdk-aac --enable-libmp3lame --enable-libopus --enable-libsrt --enable-libsoxr --enable-libfreetype --enable-libharfbuzz --enable-libfribidi --enable-ladspa --enable-lv2 --enable-librubberband --enable-alsa --disable-libpulse --enable-libjack --enable-network --enable-gnutls --enable-gcrypt --enable-asm --enable-inline-asm --enable-neon --enable-runtime-cpudetect \
 --enable-protocol='pipe,file,fd,tcp,udp,rtp,rtsp,http,https,tls,rtmp,rtmpt,rtmpe,rtmps,ffrtmpcrypt,hls,dash,libsrt,unix,cache,crypto,concat' \
 --enable-bsf='aac_adtstoasc,av1_frame_merge,av1_frame_split,av1_metadata,dca_core,extract_extradata,h264_metadata,h264_mp4toannexb,hevc_metadata,hevc_mp4toannexb,mjpeg2jpeg,mpeg2_metadata,mpeg4_unpack_bframes,null,opus_metadata,pcm_rechunk,truehd_core,vp9_metadata,vp9_superframe' \
 --enable-filter='silenceremove,atempo,gblur_vulkan,adelay,extrastereo,tonemap,unsand,format,acopy,copy,anull,framestep,settb,anullsink,anullsrc,null,nullsink,nullsrc,firequalizer,realtime,latency,colorspace,colormatrix,colorlevels,scale_v4l2m2m,deinterlace_v4l2m2m,vulkan,vulkan_filter,libplacebo,hwmap,hwupload,hwdownload,scale_vulkan,flip_vulkan,hflip_vulkan,vflip_vulkan,transpose_vulkan,chromaber_vulkan,color_vulkan,gblur_vulkan,nlmeans_vulkan,overlay_vulkan,xfade_vulkan,bwdif_vulkan,scale,fps,setdar,setpts,asettb,asetpts,concat,aresample,aformat,volume,loudnorm,equalizer,bass,treble,crystalizer,ladspa,lv2,rubberband,afifo,asplit,amix,anequalizer,surround,stereowiden,overlay,drawtext,pad,pan,yadif,crop,aevalsrc,smptebars,testsrc,testsrc2' \
 --enable-decoder='jpeg2000,ape,apng,mjpegb,jpegls,mjpeg,png,prores,prores_raw,wavpack,wrapped_avframe,libfdk_aac,h263_v4l2m2m,h264_v4l2m2m,hevc_v4l2m2m,mpeg1_v4l2m2m,mpeg2_v4l2m2m,mpeg4_v4l2m2m,vc1_v4l2m2m,vp8_v4l2m2m,vp9_v4l2m2m,hevc_v4l2request,h264,hevc,mpeg1video,mpeg2video,mpeg4,mjpeg,h263,h263p,opus,aac,ac3,eac3,mp3,mpegaudio,flac,vorbis,ass,srt,pcm_bluray,pcm_dvd,pcm_f16le,pcm_f24le,pcm_f32be,pcm_f32le,pcm_f64be,pcm_f64le,pcm_lxf,pcm_mulaw,pcm_s16be,pcm_s16be_planar,pcm_s16le,pcm_s16le_planar,pcm_s24be,pcm_s24daud,pcm_s24le,pcm_s24le_planar,pcm_s32be,pcm_s32le,pcm_s32le_planar,pcm_s64be,pcm_s64le,pcm_s8,pcm_s8_planar,pcm_u16be,pcm_u16le,pcm_u24be,pcm_u24le,pcm_u32be,pcm_u32le,pcm_u8,pcm_vidc,h263dsp,mpegvideodec,qpeldsp,mov_text,dvdsub,dvbsub,rawvideo,adpcm_ms,adpcm_ima_wav,adpcm_ima_qt' \
 --enable-encoder='jpeg2000,mjpeg,jpegls,png,prores_aw,prores,prores_ks,h264_vulkan,hevc_vulkan,wrapped_avframe,libfdk_aac,h263_v4l2m2m,h264_v4l2m2m,hevc_v4l2m2m,mpeg4_v4l2m2m,vp8_v4l2m2m,libmp3lame,wavpack,libopus,flac,ass,srt,pcm_bluray,pcm_dvd,pcm_f32be,pcm_f32le,pcm_f64be,pcm_f64le,pcm_mulaw,pcm_s16be,pcm_s16be_planar,pcm_s16le,pcm_s16le_planar,pcm_s24be,pcm_s24daud,pcm_s24le,pcm_s24le_planar,pcm_s32be,pcm_s32le,pcm_s32le_planar,pcm_s64be,pcm_s64le,pcm_s8,pcm_s8_planar,pcm_u16be,pcm_u16le,pcm_u24be,pcm_u24le,pcm_u32be,pcm_u32le,pcm_u8,pcm_vidc,mov_text,rawvideo' \
 --enable-demuxer='wavpack,aac,ac3,ac4,adpcm_ima_qt,adpcm_ima_wav,adpcm_ms,aiff,asf,asf_o,av1,avi,caf,concat,dash,dts,dtshd,dv,dvbsub,dvdvideo,eac3,flac,flv,h264,hevc,hls,image2,image2pipe,image_bmp_pipe,image_jpeg_pipe,image_png_pipe,image_webp_pipe,matroska,mjpeg,mov,mp3,mpegps,mpegts,mpegvideo,null,ogg,opus,pcm_alaw,pcm_f32be,pcm_f32le,pcm_f64be,pcm_f64le,pcm_mulaw,pcm_s16be,pcm_s16le,pcm_s24be,pcm_s24le,pcm_s32be,pcm_s32le,pcm_s8,pcm_u16be,pcm_u16le,pcm_u24be,pcm_u24le,pcm_u32be,pcm_u32le,pcm_u8,pcm_vidc,rawvideo,rm,rtp,rtsp,sdp,srt,truehd,vobsub,wav,webm_dash_manifest,yuv4mpegpipe' \
 --enable-muxer='wavpack,aac,ac3,adts,adx,aiff,amr,apng,asf,ass,av1,avi,caf,dash,dts,dv,dvd,eac3,f4v,flac,flv,g722,gif,h264,hevc,hls,image2,ismv,matroska,matroska_audio,mjpeg,mkvtimestamp_v2,mov,mp2,mp3,mp4,mpeg1system,mpeg1vcd,mpeg1video,mpeg2dvd,mpeg2svcd,mpeg2video,mpeg2vob,mpegts,mpjpeg,null,ogg,oma,opus,pcm_alaw,pcm_f32be,pcm_f32le,pcm_f64be,pcm_f64le,pcm_mulaw,pcm_s16be,pcm_s16le,pcm_s24be,pcm_s24le,pcm_s32be,pcm_s32le,pcm_s8,pcm_u16be,pcm_u16le,pcm_u24be,pcm_u24le,pcm_u32be,pcm_u32le,pcm_u8,pcm_vidc,psp,rawvideo,rtmp,rtmpt,rtp,rtp_mpegts,rtsp,sap,segment,smoothstreaming,spdif,srt,swf,tee,truehd,tta,vc1,wav,webm,webm_chunk,webm_dash_manifest,webp,webvtt,yuv4mpegpipe' \
 --enable-parser='flac,jpeg2000,jpegxl,png,dvd_nav,webp,vp8,vp9,vc1,aac_latm,aac,ac3,eac3,dca,mpegaudio,mp3,vorbis,opus,flac,h264,hevc,mpegvideo,mpeg4video,mjpeg,h263,mpeg1video,av1' \
 --enable-indev='v4l2,alsa,jack,kmsgrab,lavfi' \
 --enable-outdev='v4l2,alsa,opengl,vout_drm,vout_egl' \
 --enable-xlib --disable-doc --disable-htmlpages --disable-manpages --disable-podpages --disable-txtpages  --disable-sndio \
  --disable-cuda --disable-nvenc --disable-cuda-llvm --disable-nvdec --disable-cuvid --disable-libnpp --disable-ffnvcodec --disable-cuda-nvcc --disable-libnpp --disable-ffnvcodec \
  --disable-libx264 --disable-libx265 --disable-omx --disable-omx-rpi --disable-mmal --disable-avx --disable-avx2 --disable-avx512 --disable-fma3 --disable-fma4 --disable-xop --disable-fma4  --disable-vdpau --disable-vaapi \
 --disable-indev=pulse,oss --disable-outdev=sdl,pulse,oss --disable-libpulse && make -j4 && sudo make install




# Strippen für minimale Dateigröße
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libavcode*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libavdevic*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libavfilte*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libavforma*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libavutil*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libpostpro*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libswresampl*
sudo strip --strip-unneeded /usr/lib/aarch64-linux-gnu/libswscale*

echo "Fertig! Installierte Größe:"
stat -Lc %s /usr/lib/aarch64-linux-gnu/lib{avcodec,avdevice,avfilter,avformat,avutil,postproc,swresample,swscale}.so | awk '{sum += $1} END {printf "Gesamtgröße: %.2f MB\n", sum/1024/1024}'
file /usr/lib/aarch64-linux-gnu/lib{avcodec,avdevice,avfilter,avformat,avutil,postproc,swresample,swscale}.so* | grep -v "symbolic link"
chmod +x ~/bin/build-ffmpeg-final-rpi-5.sh
EOF

git clone --depth 1 https://github.com/mpv-player/mpv.git
cd mpv 
meson setup build \
  --prefix=/usr \
  --buildtype=release \
  -Dc_args='-mcpu=cortex-a72+crypto -O3 -pipe -ftree-vectorize -flto -Wno-stringop-overflow' \
  -Dcpp_args='-mcpu=cortex-a72+crypto -O3 -pipe -ftree-vectorize -flto -Wno-stringop-overflow' \
  -Dc_link_args='-L/usr/lib/aarch64-linux-gnu -latomic -Wl,-O3,--as-needed -flto' \
  -Dcpp_link_args='-L/usr/lib/aarch64-linux-gnu -latomic -Wl,-O3,--as-needed -flto -lstdc++ \
  -lplacebo -lvulkan -lgbm -ldrm -lepoxy -lEGL -lGLESv2 \
  -Wl,--start-group -lshaderc_combined -lglslang -lMachineIndependent -lGenericCodeGen -lSPIRV -lSPIRV-Tools-opt -lSPIRV-Tools -Wl,--end-group \
  -lm -lpthread' \
   -Dwayland=enabled \
   -Db_lto=true \
  -Dvulkan=enabled \
  -Dshaderc=disabled \
   -Ddmabuf-wayland=enabled \
  -Ddrm=enabled \
  -Dgbm=enabled \
  -Degl-wayland=enabled \
  -Degl-drm=enabled \
  -Dgl=enabled \
  -Dalsa=enabled \
  -Dpipewire=enabled \
  -Dpulse=disabled \
  -Dx11=disabled \
  -Dvaapi=disabled \
  -Dvdpau=disabled \
  -Dvdpau-gl-x11=disabled \
  -Dandroid-media-ndk=disabled \
  -Dmacos-11-features=disabled \
  -Dmacos-touchbar=disabled \
  -Dswift-build=disabled \
  -Dwin32-smtc=disabled \
  -Dd3d11=disabled \
  -Ddirect3d=disabled \
  -Dsdl2-video=disabled \
  -Dsdl2-audio=disabled \
  -Dopenal=disabled \
  -Dmanpage-build=disabled \
  -Dhtml-build=disabled -Dlibmpv=true 

sudo meson install -C build

EOF

chmod +x bin/build-ffmpeg-final-rpi-5.sh



##########################################

0-40


meson setup build \
  --prefix=/usr \
  --buildtype=release \
  -Dc_args='-mcpu=cortex-a76+crypto -O3 -pipe -ftree-vectorize -flto -Wno-stringop-overflow' \
  -Dcpp_args='-mcpu=cortex-a76+crypto -O3 -pipe -ftree-vectorize -flto -Wno-stringop-overflow' \
  -Dc_link_args='-L/usr/lib/aarch64-linux-gnu -latomic -Wl,-O3,--as-needed -flto' \
  -Dcpp_link_args='-L/usr/lib/aarch64-linux-gnu -latomic -Wl,-O3,--as-needed -flto -lstdc++' \
   -Dwayland=enabled \
   -Db_lto=true \
  -Dshaderc=disabled \
  -Ddrm=enabled \
  -Dgbm=enabled \
  -Degl-wayland=enabled \
  -Degl-drm=enabled \
  -Dgl=enabled \
  -Dalsa=enabled \
  -Dpipewire=enabled \
  -Dpulse=disabled \
  -Dx11=enabled \
  -Dvaapi=disabled \
  -Dvdpau=disabled \
  -Dvdpau-gl-x11=disabled \
  -Damf=disabled \
  -Dandroid-media-ndk=disabled \
  -Dmacos-11-features=disabled \
  -Dmacos-touchbar=disabled \
  -Dswift-build=disabled \
  -Dwin32-smtc=disabled \
  -Dd3d11=disabled \
  -Ddirect3d=disabled \
  -Dsdl2-video=disabled \
  -Dsdl2-audio=disabled \
  -Dopenal=disabled \
  -Dmanpage-build=disabled \
  -Dhtml-build=disabled -Dlibmpv=true 


  ninja -C build -j4

sudo meson install -C build



#########################################  TEST ###############################################

./configure \
  --prefix=/usr \
  --libdir=/usr/lib/aarch64-linux-gnu \
  --incdir=/usr/include/aarch64-linux-gnu \
  --extra-version=ultra-pi5 \
  --arch=aarch64 \
  --target-os=linux \
  --cpu=cortex-a76 \
  --extra-cflags="-mcpu=cortex-a76+crypto -O3 -flto=auto -fomit-frame-pointer -pipe -fno-semantic-interposition" \
  --extra-ldflags="-flto=auto -Wl,-O3 -Wl,--hash-style=gnu -Wl,--as-needed" \
  --enable-shared \
  --disable-static \
  --disable-debug \
  --enable-stripping \
  --enable-hardcoded-tables \
  --enable-pic \
  --enable-pthreads \
  --enable-gpl \
  --enable-version3 \
  --enable-nonfree \
  --enable-lto \
  --enable-neon \
  --enable-asm \
  --enable-inline-asm \
  --enable-runtime-cpudetect \
  --disable-everything \
  --disable-hwaccels \
  --disable-doc \
  --disable-htmlpages \
  --disable-manpages \
  --disable-podpages \
  --disable-txtpages \
  --disable-sdl2 \
  --disable-sndio \
  --disable-libpulse \
  --disable-libx264 \
  --disable-libx265 \
  --disable-omx \
  --disable-omx-rpi \
  --disable-mmal \
  --disable-cuda \
  --disable-nvenc \
  --disable-cuda-llvm \
  --disable-nvdec \
  --disable-cuvid \
  --disable-libnpp \
  --disable-ffnvcodec \
  --disable-cuda-nvcc \
  --disable-vdpau \
  --disable-vaapi \
  --disable-avx \
  --disable-avx2 \
  --disable-avx512 \
  --disable-fma3 \
  --disable-fma4 \
  --disable-xop \
  --disable-indev=pulse,oss \
  --disable-outdev=sdl,pulse,oss \
  --enable-ffmpeg \
  --enable-ffprobe \
  --enable-ffplay \
  --enable-avcodec \
  --enable-avformat \
  --enable-avfilter \
  --enable-swresample \
  --enable-swscale \
  --enable-avdevice \
  --enable-network \
  --enable-gnutls \
  --enable-gcrypt \
  --enable-libxml2 \
  --enable-libdrm \
  --enable-libudev \
  --enable-epoxy \
  --enable-opengl \
  --enable-vulkan \
  --enable-libshaderc \
  --enable-libplacebo \
  --enable-vout-egl \
  --enable-vout-drm \
  --enable-xlib \
  --enable-v4l2-request \
  --enable-hwaccel=hevc_v4l2request \
  --enable-libdav1d \
  --enable-libdvdnav \
  --enable-libdvdread \
  --enable-libass \
  --enable-libfreetype \
  --enable-libharfbuzz \
  --enable-libfribidi \
  --enable-libfdk-aac \
  --enable-libmp3lame \
  --enable-libopus \
  --enable-libsoxr \
  --enable-librubberband \
  --enable-ladspa \
  --enable-lv2 \
  --enable-libsrt \
  --enable-alsa \
  --enable-libjack \
  --enable-indev='v4l2,alsa,jack,kmsgrab,lavfi' \
  --enable-outdev='v4l2,alsa,opengl,vout_drm,vout_egl' \
  --enable-decoder='hevc_v4l2request,libdav1d,h264,hevc,vp8,vp9,av1,mpeg1video,mpeg2video,mpeg4,mjpeg,vc1,h263,h263p,png,apng,webp,jpeg2000,jpegls,prores,prores_raw,wrapped_avframe,rawvideo,libfdk_aac,aac,ac3,eac3,dts,truehd,mlp,mp3,mpegaudio,flac,vorbis,opus,wavpack,ape,alac,pcm_bluray,pcm_dvd,pcm_f16le,pcm_f24le,pcm_f32be,pcm_f32le,pcm_f64be,pcm_f64le,pcm_lxf,pcm_mulaw,pcm_alaw,pcm_s16be,pcm_s16be_planar,pcm_s16le,pcm_s16le_planar,pcm_s24be,pcm_s24daud,pcm_s24le,pcm_s24le_planar,pcm_s32be,pcm_s32le,pcm_s32le_planar,pcm_s64be,pcm_s64le,pcm_s8,pcm_s8_planar,pcm_u16be,pcm_u16le,pcm_u24be,pcm_u24le,pcm_u32be,pcm_u32le,pcm_u8,pcm_vidc,ass,srt,subrip,ssa,mov_text,dvdsub,dvbsub,pgssub,webvtt' \
  --enable-encoder='mjpeg,png,prores_ks,wrapped_avframe,rawvideo,libfdk_aac,libmp3lame,libopus,flac,wavpack,pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le,ass,srt,mov_text,webvtt' \
  --enable-parser='h264,hevc,vp8,vp9,av1,mpegvideo,mpeg4video,mjpeg,vc1,h263,aac,aac_latm,ac3,dca,mpegaudio,vorbis,opus,flac,png,webp,jpeg2000,dvd_nav' \
  --enable-demuxer='matroska,mov,mp4,mpegts,mpegps,mpegvideo,flv,avi,asf,asf_o,ogg,webm_dash_manifest,hls,dash,rtp,rtsp,sdp,srt,h264,hevc,av1,mjpeg,rawvideo,yuv4mpegpipe,aac,ac3,eac3,dts,dtshd,truehd,mp3,flac,wav,aiff,caf,ogg,opus,ape,wavpack,dvdvideo,dvbsub,vobsub,ass,srt,webvtt,image2,image2pipe,concat,pipe,null' \
  --enable-muxer='matroska,mp4,mov,mpegts,flv,hls,dash,rtp,rtsp,libsrt,null,rawvideo,yuv4mpegpipe,pcm_s16le,wav,flac,mp3,adts,ogg,opus,ass,srt,webvtt' \
  --enable-protocol='file,pipe,fd,tcp,udp,rtp,rtsp,http,https,tls,rtmp,rtmpe,rtmps,rtmpt,hls,dash,libsrt,unix,cache,crypto,concat,subfile' \
  --enable-bsf='aac_adtstoasc,av1_frame_merge,av1_frame_split,av1_metadata,dca_core,extract_extradata,h264_metadata,h264_mp4toannexb,hevc_metadata,hevc_mp4toannexb,mjpeg2jpeg,mpeg2_metadata,mpeg4_unpack_bframes,null,opus_metadata,pcm_rechunk,truehd_core,vp9_metadata,vp9_superframe' \
  --enable-filter='format,copy,acopy,null,anull,nullsrc,anullsrc,nullsink,anullsink,hwmap,hwupload,hwdownload,libplacebo,vulkan,scale_vulkan,flip_vulkan,hflip_vulkan,vflip_vulkan,transpose_vulkan,chromaber_vulkan,color_vulkan,gblur_vulkan,nlmeans_vulkan,overlay_vulkan,xfade_vulkan,bwdif_vulkan,scale,yadif,bwdif,crop,pad,overlay,drawtext,fps,setpts,settb,setdar,colorspace,colormatrix,colorlevels,tonemap,aresample,aformat,volume,loudnorm,equalizer,bass,treble,firequalizer,atempo,adelay,silenceremove,rubberband,ladspa,lv2,afifo,asplit,amix,pan,channelmap,channelsplit,surround,stereowiden,extrastereo,concat,aconcat,realtime,latency'





