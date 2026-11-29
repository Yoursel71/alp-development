#!/usr/bin/env bash
# Build on alpbahOS with the R4 development libraries installed.
# Run with systemd-run --user --scope -p MemoryMax=1500M.
set -euo pipefail
if [[ $# != 1 ]]; then
    echo "Usage: $0 WORK_DIRECTORY" >&2
    exit 2
fi

mkdir -p -- "$1"
cd -- "$1"
work=$PWD

fetch() {
    local url=$1 checksum=$2 file
    file=${url##*/}
    if [[ ! -f $file ]] || ! echo "$checksum  $file" | sha256sum --check --status; then
        curl --fail --silent --show-error --location --retry 2 --max-time 180 \
            --output "$file.part" "$url"
        echo "$checksum  $file.part" | sha256sum --check
        mv -- "$file.part" "$file"
    fi
}

x264=x264-20250815
ffmpeg=ffmpeg-9.0.1
chromium_patch=$ffmpeg-chromium_method-1.patch
fetch "https://anduin.linuxfromscratch.org/BLFS/x264/$x264.tar.xz" \
    eb9c8febcf4889d01a4fd97f67a9bec74981a67c89d04e492b74e81edd720031
fetch "https://ffmpeg.org/releases/$ffmpeg.tar.xz" \
    cf38e0e28c7e5605942c4a77755349b0145804a397af37eb1fb4c77cb237f635
fetch "https://www.linuxfromscratch.org/patches/blfs/13.1/$chromium_patch" \
    ba75bed1121425b15b485c0af10673900ab9df48d86e64a706aff3ef94f2e139

# Each invocation gets a clean build and stage. Distinct work directories can run independently.
build=$(mktemp -d "$work/build.XXXXXXXX")
mkdir "$build/x264" "$build/ffmpeg"
tar -xf "$x264.tar.xz" -C "$build/x264" --strip-components=1
tar -xf "$ffmpeg.tar.xz" -C "$build/ffmpeg" --strip-components=1
printf 'Build directory: %s\n' "$build"

(
    cd "$build/x264"
    CFLAGS="-O2 -march=x86-64 -mtune=generic" \
        ./configure --prefix=/usr --enable-shared --disable-cli
    make -j4
    make DESTDIR="$build/x264-install" install
)

(
    cd "$build/ffmpeg"
    patch -Np1 -i "$work/$chromium_patch"
    # Match each existing FFmpeg library's build configuration, adding only x264.
    export PKG_CONFIG_PATH="$build/x264-install/usr/lib/pkgconfig"
    export CPATH="$build/x264-install/usr/include"
    export LIBRARY_PATH="$build/x264-install/usr/lib"
    ./configure --prefix=/usr --enable-gpl --enable-version3 \
        --disable-static --enable-shared --disable-debug --disable-x86asm \
        --enable-libfreetype --enable-libvorbis --enable-openssl \
        --ignore-tests=enhanced-flv-av1 --docdir="/usr/share/doc/$ffmpeg" \
        --enable-libx264 --extra-cflags="-march=x86-64 -mtune=generic"
    make -j4
    make DESTDIR="$build/ffmpeg-install" install-progs install-libs
)

stage=$build/stage
install -d "$stage/usr/bin" "$stage/usr/lib" "$stage/usr/share/licenses/"{ffmpeg,x264}
install -m755 "$build/ffmpeg-install/usr/bin/"{ffmpeg,ffprobe} "$stage/usr/bin/"
find "$build/ffmpeg-install/usr/lib" "$build/x264-install/usr/lib" -maxdepth 1 \
    -type f -name '*.so.*' -exec install -m755 -t "$stage/usr/lib" {} +
install -m644 "$build/x264/COPYING" "$stage/usr/share/licenses/x264/COPYING"
install -m644 "$build/ffmpeg/COPYING.GPLv3" "$stage/usr/share/licenses/ffmpeg/COPYING.GPLv3"
printf 'Update stage: %s\n' "$stage"
