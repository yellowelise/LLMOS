#!/bin/bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
cache=/var/cache/llmos
mkdir -p "$cache"
digest=cdeb8670a0c81f51b4dc4ac61919f9b1ad917b304bf8221eb939570663d240f8
name=node-v22.23.5-linux-x64.tar.xz
cd "$cache"
exec 8>clients.lock
flock 8
if ! echo "$digest  $name" | sha256sum -c --status 2>/dev/null; then
    curl -fL --retry 3 -o "$name.part" "https://nodejs.org/dist/v22.23.5/$name"
    echo "$digest  $name.part" | sha256sum -c -
    mv "$name.part" "$name"
fi
installer="$repo/rootfs/usr/local/lib/llmos/install-clients"
key=$(sha256sum "$installer" | cut -d' ' -f1)
if [[ ! -d clients-$key ]]; then
    stage=$(mktemp -d /var/tmp/llmos-clients.XXXXXXXX)
    trap 'rm -rf -- "$stage"' EXIT
    mkdir "$stage/node"
    tar -xJf "$name" --strip-components=1 -C "$stage/node"
    install -m755 "$installer" "$stage/install"
    chown -R nobody:nogroup "$stage"
    runuser -u nobody -- env -i HOME="$stage" PATH="$stage/node/bin:/usr/bin:/bin" \
        bash "$stage/install" "$stage/clients"
    mkdir "$stage/bundle"
    mv "$stage/node" "$stage/clients" "$stage/bundle/"
    chown -R root:root "$stage/bundle"
    mv "$stage/bundle" "clients-$key"
fi
if [[ $# == 1 ]]; then
    mkdir -p "$1/opt/llmos" "$1/usr/local/bin"
    cp -a "clients-$key/." "$1/opt/llmos/"
    for cli in opencode codex claude gemini; do
        ln -sfn "/opt/llmos/clients/bin/$cli" "$1/usr/local/bin/$cli"
    done
    ln -sfn /opt/llmos/node/bin/node "$1/usr/local/bin/node"
fi
