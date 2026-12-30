#!/data/data/com.termux/files/usr/bin/bash
# Извлекает rish и rish_shizuku.dex из установленного Shizuku APK
# в каталог $HOME/bin (или в каталог из аргумента).
set -euo pipefail
umask 077
DEST="${1:-${HOME:-/data/data/com.termux/files/home}/bin}"
PKG="moe.shizuku.privileged.api"

command -v unzip >/dev/null 2>&1 || {
  echo "Не найден unzip (Termux: pkg install unzip)" >&2
  exit 1
}

APK=$(/system/bin/cmd package path "$PKG" 2>/dev/null | head -n1 | sed 's/^package://')
if [ -z "$APK" ] || [ ! -f "$APK" ]; then
  echo "Shizuku APK не найден (пакет $PKG не установлен?)" >&2
  exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
unzip -p "$APK" assets/rish > "$TMP/rish"
unzip -p "$APK" assets/rish_shizuku.dex > "$TMP/rish_shizuku.dex"
if [ ! -s "$TMP/rish" ] || [ ! -s "$TMP/rish_shizuku.dex" ]; then
  echo "В APK Shizuku не найдены assets/rish или assets/rish_shizuku.dex" >&2
  exit 1
fi
# Подставляем id терминального приложения в rish.
sed -i 's/RISH_APPLICATION_ID="PKG"/RISH_APPLICATION_ID="com.termux"/' "$TMP/rish"

mkdir -p "$DEST"
cp "$TMP/rish" "$DEST/rish"
cp "$TMP/rish_shizuku.dex" "$DEST/rish_shizuku.dex"
chmod 700 "$DEST/rish"
# На Android 14+ app_process не грузит записываемый dex.
chmod 400 "$DEST/rish_shizuku.dex"
echo "Готово: $DEST/rish, $DEST/rish_shizuku.dex"
echo "Проверка: $DEST/rish -c id  (должно показать uid=2000(shell))"
