#!/data/data/com.termux/files/usr/bin/bash
# Скачивает GitHub-сборки Termux-плагинов (совместимы с Termux из GitHub,
# НЕ совместимы с Termux из F-Droid/Play).
set -euo pipefail
DEST="${1:-${HOME:-/data/data/com.termux/files/home}/termux-plugins}"
mkdir -p "$DEST"

WIDGET_URL="https://github.com/termux/termux-widget/releases/download/v0.15.0/termux-widget-app_v0.15.0%2Bgithub.debug.apk"
API_URL="https://github.com/termux/termux-api/releases/download/v0.54.1/termux-api-app_v0.54.1%2Bgithub.debug.apk"
BOOT_URL="https://github.com/termux/termux-boot/releases/download/v0.8.1/termux-boot-app_v0.8.1%2Bgithub.debug.apk"

curl -fL --retry 3 -o "$DEST/termux-widget.apk" "$WIDGET_URL"
curl -fL --retry 3 -o "$DEST/termux-api.apk"    "$API_URL"
curl -fL --retry 3 -o "$DEST/termux-boot.apk"   "$BOOT_URL"

ls -lh "$DEST"
