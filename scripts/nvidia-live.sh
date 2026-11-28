#!/bin/bash
# Questo script viene eseguito in un namespace mount privato dalla build della ISO.
set -euo pipefail
root=$1
work=$2/nvidia
media=$3
merged=$work/root
upper=$work/layer
version=620.70.10-1
archive=https://developer.download.nvidia.com/compute/cuda/repos/debian13/x86_64
kernels=("$root"/usr/lib/modules/*)
(( ${#kernels[@]} == 1 ))
kernel=$(basename "${kernels[0]}")
mkdir -p "$merged" "$upper" "$work/overlay-work"
mount -t overlay overlay -o "lowerdir=$root,upperdir=$upper,workdir=$work/overlay-work" "$merged"
mount -t proc proc "$merged/proc"
mount --rbind /dev "$merged/dev"
mount -t sysfs -o ro sysfs "$merged/sys"
mount -t tmpfs tmpfs "$merged/run"
cd "$merged"

# La risoluzione DNS e l'inibizione dei servizi valgono solo durante la build.
for file in etc/resolv.conf usr/sbin/policy-rc.d; do
    if [[ -e $file || -L $file ]]; then mv "$file" "$work/${file##*/}.original"; fi
done
cp -L /etc/resolv.conf etc/resolv.conf
printf '#!/bin/sh\nexit 101\n' >usr/sbin/policy-rc.d
chmod 755 usr/sbin/policy-rc.d
curl -fLsS --retry 3 "$archive/cuda-keyring_1.1-1_all.deb" -o "$work/keyring.deb"
echo "d0d4ef986a44400f9db33c600ef33a985175e7cc63d805a10e1839c7a1e78f5f  $work/keyring.deb" | sha256sum -c -
dpkg-deb -x "$work/keyring.deb" "$work/keyring"
install -m644 "$work/keyring/usr/share/keyrings/cuda-archive-keyring.gpg" usr/share/keyrings/
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/cuda-archive-keyring.gpg] $archive/ /" >etc/apt/sources.list.d/llmos-nvidia.list
export DEBIAN_FRONTEND=noninteractive
chroot . apt-get -o Acquire::Retries=3 update --error-on=any
mkdir -p etc/dkms/framework.conf.d
echo "parallel_jobs=${LLMOS_JOBS:-4}" >etc/dkms/framework.conf.d/llmos-build.conf
chroot . apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
    "linux-headers-$kernel" "nvidia-driver-cuda=$version" "nvidia-kernel-open-dkms=$version" "libcuda1=$version"
chroot . dkms autoinstall -k "$kernel"
chroot . depmod "$kernel"
for module in nvidia nvidia_uvm; do
    test "$(chroot . modinfo -k "$kernel" -F version "$module")" = "${version%-*}"
done
chroot . sh -ec 'command -v nvidia-smi; ldconfig -p | grep -F libcuda.so.1'
# Le chiavi di firma generate per questa build non appartengono alla live.
rm -f var/lib/dkms/mok.key var/lib/dkms/mok.pub etc/dkms/framework.conf.d/llmos-build.conf
for file in etc/resolv.conf usr/sbin/policy-rc.d; do
    rm -f "$file"
    if [[ -e $work/${file##*/}.original || -L $work/${file##*/}.original ]]; then
        mv "$work/${file##*/}.original" "$file"
    fi
done
chroot . apt-get clean
cd "$work"
umount -R "$merged"
# Gli indici APT e l'initramfs creato da DKMS non servono al boot dal supporto live.
mksquashfs "$upper" "$media/nvidia.squashfs" -noappend -no-progress -comp zstd \
    -processors "${LLMOS_JOBS:-4}" -e boot var/lib/apt/lists var/cache/apt var/log var/lib/dkms
printf '%s\n' filesystem.squashfs >"$media/filesystem.module"
printf '%s\n' filesystem.squashfs nvidia.squashfs >"$media/llmos-nvidia.module"
