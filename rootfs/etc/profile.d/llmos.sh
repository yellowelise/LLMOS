# Apri la console dopo il login locale. Invio nel menu restituisce la shell.
if [ -t 0 ] && [ "$(tty)" = /dev/tty1 ] && [ "$(id -u)" != 0 ] && [ -z "${LLMOS_STARTED:-}" ]; then
    export LLMOS_STARTED=1
    /usr/local/bin/llmos
fi
