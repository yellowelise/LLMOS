#!/bin/bash
set -euo pipefail
root=$1
mapfile -t browser_packages < "$(dirname "$0")/browser-packages"
mount --make-rprivate /
mount -t proc proc "$root/proc"
mount --rbind /dev "$root/dev"
mount --rbind /sys "$root/sys"
mount -t tmpfs tmpfs "$root/run"
cd "$root"
if [ -e etc/resolv.conf ] || [ -L etc/resolv.conf ]; then
    mv etc/resolv.conf etc/resolv.conf.build-save
fi
cp -L /etc/resolv.conf etc/resolv.conf
if [ -e usr/sbin/policy-rc.d ]; then mv usr/sbin/policy-rc.d usr/sbin/policy-rc.d.build-save; fi
printf '#!/bin/sh\nexit 101\n' > usr/sbin/policy-rc.d
chmod 755 usr/sbin/policy-rc.d
rm -f etc/apt/sources.list etc/apt/sources.list.d/*.list etc/apt/sources.list.d/*.sources
install -m644 usr/local/share/llmos/debian.sources etc/apt/sources.list.d/debian.sources
chroot "$root" apt-get -o Acquire::Retries=3 update --error-on=any
DEBIAN_FRONTEND=noninteractive chroot "$root" apt-get -o Acquire::Retries=3 install -y --no-install-recommends network-manager wpasupplicant os-prober python3-venv python3-dev gcc git console-setup-linux exfatprogs tmux pulseaudio "${browser_packages[@]}"
chroot "$root" apt-get clean
chroot "$root" systemctl enable NetworkManager
rm -f usr/sbin/policy-rc.d etc/resolv.conf
if [ -e usr/sbin/policy-rc.d.build-save ]; then mv usr/sbin/policy-rc.d.build-save usr/sbin/policy-rc.d; fi
if [ -e etc/resolv.conf.build-save ] || [ -L etc/resolv.conf.build-save ]; then
    mv etc/resolv.conf.build-save etc/resolv.conf
fi
