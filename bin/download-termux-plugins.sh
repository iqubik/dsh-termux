#!/data/data/com.termux/files/usr/bin/bash
# Скачивает GitHub-сборки Termux-плагинов (совместимы с Termux из GitHub,
# НЕ совместимы с Termux из F-Droid/Play).
# Файлы проверяются по закреплённым SHA-256 до переименования в итоговое имя.
set -euo pipefail
umask 077
DEST="${1:-${HOME:-/data/data/com.termux/files/home}/termux-plugins}"
mkdir -p "$DEST"

WIDGET_URL="https://github.com/termux/termux-widget/releases/download/v0.15.0/termux-widget-app_v0.15.0%2Bgithub.debug.apk"
API_URL="https://github.com/termux/termux-api/releases/download/v0.54.1/termux-api-app_v0.54.1%2Bgithub.debug.apk"
BOOT_URL="https://github.com/termux/termux-boot/releases/download/v0.8.1/termux-boot-app_v0.8.1%2Bgithub.debug.apk"

WIDGET_SHA256="780ae459be479bedef2146eb00f7bc79f2a4f89dba2bffa7b55c470165bc66ed"
API_SHA256="9e94ee452f9483ac80bfce2556b54645255a3809455ca044dc98221003be452e"
BOOT_SHA256="97e6d336f05b59f7cb25e8efa7173e0a6e665f3022b75c6d55a69b6399ecacc8"

command -v sha256sum >/dev/null 2>&1 || {
  echo "Не найден sha256sum (Termux: coreutils)" >&2
  exit 1
}

fetch_apk() {
  local name="$1" url="$2" want="$3" part actual
  part="$DEST/$name.part"
  rm -f "$part"
  curl -fL --retry 3 --proto '=https' --tlsv1.2 -o "$part" "$url"
  actual=$(sha256sum "$part" | awk '{print $1}')
  if [ "$actual" != "$want" ]; then
    echo "SHA-256 не совпадает для $name (ожидалось $want, получено $actual)" >&2
    rm -f "$part"
    exit 1
  fi
  mv -f "$part" "$DEST/$name"
  chmod 600 "$DEST/$name" 2>/dev/null || true
  echo "OK: $DEST/$name"
}

fetch_apk termux-widget.apk "$WIDGET_URL" "$WIDGET_SHA256"
fetch_apk termux-api.apk    "$API_URL"    "$API_SHA256"
fetch_apk termux-boot.apk   "$BOOT_URL"   "$BOOT_SHA256"

ls -lh "$DEST"
