#!/bin/bash
# Eseguire su Debian 13 amd64 come root. Il workspace può risiedere su NTFS.
set -euo pipefail
test "$(id -u)" = 0 && test "$(dpkg --print-architecture)" = amd64 || { echo "Serve Debian amd64, utente root."; exit 1; }
repo=$(cd "$(dirname "$0")/.." && pwd)
cache=/var/cache/llmos
install -d -m 700 "$cache"
exec 9>"$cache/build.lock"
flock 9
work=$(mktemp -d /var/tmp/llmos-build.XXXXXXXX)
out=$(mktemp -d "$repo/dist.XXXXXXXX")
trap 'rm -rf -- "$work" "$out"' EXIT
cd "$cache"

fetch() {
    local url=$1 name=$2 digest=$3
    if ! echo "$digest  $name" | sha256sum --check --status 2>/dev/null; then
        curl -fL --retry 3 -o "$name.part" "$url"
        echo "$digest  $name.part" | sha256sum -c -
        mv "$name.part" "$name"
    fi
}

iso=debian-live-13.8.0-amd64-standard.iso
mirror=${DEBIAN_IMAGE_MIRROR:-https://cdimage.debian.org/debian-cd/13.8.0-live/amd64/iso-hybrid}
fetch "$mirror/$iso" debian.iso fc9822eea307a45ad3ff0ab4649c977658710c681cadbf2ae5efef4347c67394
source "$repo/rootfs/usr/local/share/llmos/llama-version.sh"
archive="llama-$llama_commit.tar.gz"
fetch "https://codeload.github.com/ggml-org/llama.cpp/tar.gz/$llama_commit" "$archive" "$llama_sha256"

mkdir -p "$work/src"
tar -xzf "$archive" --strip-components=1 -C "$work/src"
turn_patch="$repo/rootfs/usr/local/share/llmos/llama-turn.patch"
patch -d "$work/src" -p1 < "$turn_patch"
cpu="$cache/cpu-$llama_commit-$(sha256sum "$turn_patch" | cut -c1-16)"
cmake -S "$work/src" -B "$work/cpu" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF \
    -DGGML_NATIVE=OFF -DGGML_SSE42=OFF -DGGML_AVX=OFF -DGGML_AVX2=OFF -DGGML_F16C=OFF \
    -DGGML_FMA=OFF -DGGML_BMI2=OFF -DLLAMA_OPENSSL=OFF -DLLAMA_BUILD_TESTS=OFF \
    -DLLAMA_USE_PREBUILT_UI=OFF -DLLAMA_BUILD_NUMBER="$llama_build" -DLLAMA_BUILD_COMMIT="${llama_commit:0:9}"
if [ ! -x "$cpu" ]; then
    cmake --build "$work/cpu" --target llama-cli -j "${LLMOS_JOBS:-4}"
    install -s "$work/cpu/bin/llama-cli" "$cpu.part"
    mv "$cpu.part" "$cpu"
fi

media="$work/media"
root="$work/root"
mkdir -p "$media/live" "$media/install"
xorriso -osirrox on -indev debian.iso \
    -extract /live/filesystem.squashfs "$work/original.squashfs" \
    -extract /install/initrd.gz "$media/install/initrd.gz" \
    -extract /md5sum.txt "$work/original.md5"
unsquashfs -no-progress -d "$root" "$work/original.squashfs"
cp -r "$repo/rootfs/." "$root/"
chmod 755 "$root"/usr/local/{bin/llmos*,sbin/llmos-*,lib/llmos/install-*}
chmod 644 "$root/usr/lib/systemd/system/llmos-font.service"
install -D "$cpu" "$root/usr/local/lib/llmos/llama-cli"
share="$root/usr/local/share/llmos"
python3 - "$share/gguf-models.json" > "$work/bundled-models" <<'PY'
import json
import sys
with open(sys.argv[1]) as catalog:
    for model in json.load(catalog):
        if model.get("bundled"):
            url = "https://huggingface.co/{repo}/resolve/{revision}/{filename}".format(**model)
            print(model["filename"], url, model["sha256"], sep="\t")
PY
while IFS=$'\t' read -r filename url digest; do
    fetch "$url" "$filename" "$digest"
    install -Dm644 "$filename" "$share/models/$filename"
done < "$work/bundled-models"
install -m644 "$archive" "$share/llama.cpp.tar.gz"
install -m644 "$work/src/LICENSE" "$share/LICENSE-llama.cpp"
install -m644 "$repo/licenses/Qwen2.5-0.5B-Instruct.txt" "$share/LICENSE-Qwen"
install -m644 "$root/usr/share/common-licenses/Apache-2.0" "$share/LICENSE-Gemma"
install -m644 "$repo/README.md" "$share/README.md"
# Processi e mount del chroot restano nello spazio dei nomi della build.
unshare --mount --propagation private bash "$repo/scripts/network-chroot.sh" "$root"
bash "$repo/scripts/client-bundle.sh" "$root"
chroot "$root" systemctl enable llmos-font.service
chroot "$root" systemctl enable llmos-font.service
chroot "$root" systemctl set-default multi-user.target
chroot "$root" dpkg-query -W -f='${Package}\t${Version}\n' > "$media/live/filesystem.packages"
unshare --mount --propagation private bash "$repo/scripts/nvidia-live.sh" "$root" "$work" "$media/live"

cp -r "$repo/media/." "$media/"
cp "$media/boot/grub/grub.cfg" "$media/boot/grub/loopback.cfg"
theme=/boot/grub/themes/llmos
install -Dm644 "$repo/branding/theme.txt" "$media$theme/theme.txt"
python3 "$repo/scripts/artwork.py" "$repo/branding/reactor.png" "$media$theme/reactor.png" 1024 768
python3 "$repo/scripts/artwork.py" "$repo/branding/reactor.png" "$media/isolinux/splash.png" 640 480
mkdir -p "$root$theme"
cp "$media$theme/"* "$root$theme/"

cp -r "$repo/installer" "$work/init"
chmod 755 "$work/init/usr/bin/llmos-welcome"
chmod u+w "$media/install/initrd.gz"
(cd "$work/init"; find . -type f -print0 | cpio --null -o --format=newc --owner=0:0 | gzip -n) >> "$media/install/initrd.gz"
mksquashfs "$root" "$media/live/filesystem.squashfs" -comp zstd -Xcompression-level 10 -noappend -no-progress -processors "${LLMOS_JOBS:-4}"
name=LLMOS-13.8-r2.5.6-live-amd64.iso
xorriso -osirrox on -indev debian.iso -extract / "$work/tree"
chmod -R u+w "$work/tree"
cp -r "$media/." "$work/tree/"
bash "$repo/scripts/usb-image.sh" "$work/tree" "$work" "$out/$name"
(cd "$out"; sha256sum "$name" > "$name.sha256")
mkdir -p "$repo/dist"
mv -f "$out/$name" "$out/$name.sha256" "$repo/dist/"
