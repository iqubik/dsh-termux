#!/data/data/com.termux/files/usr/bin/bash
# Удаляет установленные скрипты (логи и конфиги остаются).
set -uo pipefail

# Удаление должно идти из Termux: внутри Debian HOME=/root и пути будут неверными.
if [ "${container:-}" = "proot-distro" ] || [ -n "${DSH_INSTALL_DIR:-}" ]; then
  echo "Запусти uninstall.sh из Termux (не из Debian proot)." >&2
  exit 1
fi

TERMUX_HOME="${TERMUX_HOME:-${HOME:-/data/data/com.termux/files/home}}"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
BIN="$TERMUX_HOME/bin"

for c in dsh-ctl dsh-start dsh-stop dsh-restart dsh-open dsh-status dsh-url dsh-logs rsh phone-ocr adb-connect cdp-connect cdp; do
  rm -f "$PREFIX/bin/$c"
done
ROOTFS="${PROOT_DISTRO_DEBIAN_ROOTFS:-$PREFIX/var/lib/proot-distro/containers/debian/rootfs}"
if [ -d "$ROOTFS/usr/local/bin" ]; then
  for c in dsh-ctl dsh-start dsh-stop dsh-restart dsh-open dsh-status dsh-url dsh-logs rsh phone-ocr adb-connect cdp-connect cdp; do
    rm -f "$ROOTFS/usr/local/bin/$c"
  done
fi
rm -f "$BIN/dsh-ctl" "$BIN/rsh" "$BIN/extract-rish.sh" \
      "$BIN/download-termux-plugins.sh" "$BIN/install-termux-plugins" \
      "$BIN/shizuku-install-plugins" \
      "$BIN/rish_shizuku.dex" \
      "$BIN/phone-ocr" "$BIN/adb-connect" "$BIN/cdp-connect" "$BIN/cdp.mjs"
rm -f "$TERMUX_HOME/.shortcuts/DSH-LOG" "$TERMUX_HOME/.shortcuts/DSH-STATUS"
rm -f "$TERMUX_HOME/.shortcuts/tasks/DSH-OPEN" "$TERMUX_HOME/.shortcuts/tasks/DSH-START" \
      "$TERMUX_HOME/.shortcuts/tasks/DSH-STOP" "$TERMUX_HOME/.shortcuts/tasks/DSH-RESTART"
rm -f "$TERMUX_HOME/.termux/boot/50-dsh.sh"
rm -f "$TERMUX_HOME/.termux/widget/dynamic_shortcuts/"DSH-*
echo "Удалено."
