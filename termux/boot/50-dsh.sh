#!/data/data/com.termux/files/usr/bin/bash
# Автозапуск DSH при загрузке (нужно приложение Termux:Boot).
termux-wake-lock >/dev/null 2>&1 || true
exec "${HOME:-/data/data/com.termux/files/home}/bin/dsh-ctl" start
