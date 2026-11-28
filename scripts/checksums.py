"""Manifesto del controllo integrità di Debian Installer."""
from hashlib import file_digest
from pathlib import Path
import sys

tree = Path(sys.argv[1])
# xorriso genera il catalogo e modifica l'immagine El Torito durante la scrittura.
skip = {"md5sum.txt", "boot/grub/boot.cat", "boot/grub/i386-pc/eltorito.img"}
with (tree / "md5sum.txt").open("w") as manifest:
    for file in sorted(tree.rglob("*")):
        name = file.relative_to(tree).as_posix()
        if name not in skip and not file.is_symlink() and file.is_file():
            with file.open("rb") as stream:
                manifest.write(f"{file_digest(stream, 'md5').hexdigest()}  ./{name}\n")
