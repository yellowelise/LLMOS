#!/bin/bash
# Crea esclusivamente un file immagine. Nessun dispositivo fisico viene scritto.
set -euo pipefail
tree=$1
work=$2
target=$3
size=${LLMOS_DATA_MIB:-2048}
[[ $size =~ ^[0-9]+$ ]] && ((size >= 64)) || { echo "LLMOS_DATA_MIB deve essere almeno 64."; exit 1; }
truncate -s "${size}M" "$work/projects.exfat"
mkfs.exfat -L LLMOSDATA "$work/projects.exfat"
mkdir -p "$tree/llmos" "$tree/boot/grub/i386-pc"
touch "$tree/llmos/r2-live"
printf '%s\n' 'search --file --set=root /llmos/r2-live' 'set prefix=($root)/boot/grub' 'configfile $prefix/grub.cfg' >"$work/boot.cfg"
cp /usr/lib/grub/i386-pc/{*.mod,*.lst} "$tree/boot/grub/i386-pc/"
grub-mkimage -O i386-pc-eltorito -p /boot/grub -c "$work/boot.cfg" \
    -o "$tree/boot/grub/i386-pc/eltorito.img" biosdisk iso9660 part_gpt normal configfile search search_fs_file linux
python3 "$(dirname "$0")/checksums.py" "$tree"
# ESP Debian firmata. La terza partizione GPT è Microsoft Basic Data.
xorriso -as mkisofs -iso-level 3 -r -J -joliet-long -V LLMOS_R2 -o "$target" \
    --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
    -no-pad -partition_offset 16 -iso_mbr_part_type 0FC63DAF-8483-4772-8E79-3D69D8477DE4 \
    -append_partition 2 0xef "$tree/boot/grub/efi.img" \
    -append_partition 3 0x07 "$work/projects.exfat" -appended_part_as_gpt \
    -c boot/grub/boot.cat -b boot/grub/i386-pc/eltorito.img -no-emul-boot \
    -boot-load-size 4 -boot-info-table --grub2-boot-info \
    -eltorito-alt-boot -e '--interval:appended_partition_2:all::' -no-emul-boot "$tree"
