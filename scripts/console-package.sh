#!/bin/bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
pkg=$1
out=$2
install -d "$pkg/usr/local" "$pkg/DEBIAN" "$pkg/etc/profile.d" "$pkg/usr/lib/systemd/system"
cp -r "$repo/rootfs/usr/local/." "$pkg/usr/local/"
install -m755 "${3:?binario llama.cpp richiesto}" "$pkg/usr/local/lib/llmos/llama-cli"
source "$repo/rootfs/usr/local/share/llmos/llama-version.sh"
archive="/var/cache/llmos/llama-$llama_commit.tar.gz"
echo "$llama_sha256  $archive" | sha256sum --check --status
install -m644 "$archive" "$pkg/usr/local/share/llmos/llama.cpp.tar.gz"
install -m644 "$repo/README.md" "$pkg/usr/local/share/llmos/README.md"
cp "$repo/rootfs/etc/profile.d/"*.sh "$pkg/etc/profile.d/"
install -m644 "$repo/rootfs/usr/lib/systemd/system/llmos-font.service" "$pkg/usr/lib/systemd/system/"
chmod 755 "$pkg/usr/local/bin/"* "$pkg/usr/local/sbin/"* "$pkg/usr/local/lib/llmos/install-"*
bash "$repo/scripts/client-bundle.sh" "$pkg"
browser_deps=$(paste -sd, "$repo/scripts/browser-packages")
cat >"$pkg/DEBIAN/control" <<CONTROL
Package: llmos-console
Version: 2.6.0
Architecture: amd64
Maintainer: LLMOS
Depends: python3, python3-venv, python3-dev, gcc, curl, ca-certificates, sudo, util-linux, kbd, console-setup-linux, git, network-manager, exfatprogs, tmux, $browser_deps
Recommends: pulseaudio | pipewire-pulse
Description: Console AI LLMOS per Debian 13 amd64 e client da terminale
CONTROL
cat >"$pkg/DEBIAN/postinst" <<'POSTINST'
#!/bin/sh
set -eu
systemctl enable llmos-font.service
if [ -d /run/systemd/system ] && ! systemd-detect-virt --chroot --quiet; then
    systemctl daemon-reload
    systemctl restart llmos-font.service || true
fi
POSTINST
chmod 755 "$pkg/DEBIAN/postinst"
dpkg-deb --root-owner-group -Zzstd -z5 --build "$pkg" "$out"
