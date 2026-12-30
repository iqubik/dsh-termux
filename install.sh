#!/data/data/com.termux/files/usr/bin/bash
# Установка скриптов DSH/Termux из этого репозитория (запускать в Termux).
set -euo pipefail
umask 077

# Установка должна идти из Termux: внутри Debian HOME=/root, и файлы уехали бы не туда.
if [ "${container:-}" = "proot-distro" ] || [ -n "${DSH_INSTALL_DIR:-}" ]; then
  echo "Запусти install.sh из Termux (не из Debian proot)." >&2
  exit 1
fi

REPO="$(cd -- "$(dirname -- "$0")" && pwd)"
TERMUX_HOME="${TERMUX_HOME:-${HOME:-/data/data/com.termux/files/home}}"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
BIN="$TERMUX_HOME/bin"

mkdir -p "$BIN" "$TERMUX_HOME/.shortcuts/tasks" "$TERMUX_HOME/.termux/boot" "$TERMUX_HOME/.termux/widget/dynamic_shortcuts"

install_script() {
  mkdir -p "$(dirname "$1")"
  cp "$2" "$1"
  chmod 700 "$1"
}

for f in dsh-ctl rsh extract-rish.sh download-termux-plugins.sh install-termux-plugins shizuku-install-plugins phone-ocr adb-connect cdp-connect cdp.mjs; do
  install_script "$BIN/$f" "$REPO/bin/$f"
done
for f in DSH-LOG DSH-STATUS; do
  install_script "$TERMUX_HOME/.shortcuts/$f" "$REPO/shortcuts/$f"
done
for f in DSH-OPEN DSH-START DSH-STOP DSH-RESTART; do
  install_script "$TERMUX_HOME/.shortcuts/tasks/$f" "$REPO/shortcuts/tasks/$f"
done
install_script "$TERMUX_HOME/.termux/boot/50-dsh.sh" "$REPO/termux/boot/50-dsh.sh"

# команды в PATH Termux (все dsh-* — это один скрипт dsh-ctl)
for c in dsh-ctl dsh-start dsh-stop dsh-restart dsh-open dsh-status dsh-url dsh-logs; do
  ln -sfn "$BIN/dsh-ctl" "$PREFIX/bin/$c"
done
ln -sfn "$BIN/rsh" "$PREFIX/bin/rsh"
ln -sfn "$BIN/phone-ocr" "$PREFIX/bin/phone-ocr"
ln -sfn "$BIN/adb-connect" "$PREFIX/bin/adb-connect"
ln -sfn "$BIN/cdp-connect" "$PREFIX/bin/cdp-connect"
ln -sfn "$BIN/cdp.mjs" "$PREFIX/bin/cdp"

# динамические ярлыки Termux:Widget
WID="$TERMUX_HOME/.termux/widget/dynamic_shortcuts"
for n in DSH-OPEN DSH-START DSH-STOP DSH-RESTART; do
  ln -sfn "$TERMUX_HOME/.shortcuts/tasks/$n" "$WID/$n"
done
for n in DSH-STATUS DSH-LOG; do
  ln -sfn "$TERMUX_HOME/.shortcuts/$n" "$WID/$n"
done

# те же команды внутри Debian proot (если контейнер есть)
ROOTFS="${PROOT_DISTRO_DEBIAN_ROOTFS:-$PREFIX/var/lib/proot-distro/containers/debian/rootfs}"
if [ -d "$ROOTFS/usr/local/bin" ]; then
  for c in dsh-ctl dsh-start dsh-stop dsh-restart dsh-open dsh-status dsh-url dsh-logs; do
    ln -sfn "$BIN/dsh-ctl" "$ROOTFS/usr/local/bin/$c"
  done
  ln -sfn "$BIN/rsh" "$ROOTFS/usr/local/bin/rsh"
  ln -sfn "$BIN/phone-ocr" "$ROOTFS/usr/local/bin/phone-ocr"
  ln -sfn "$BIN/adb-connect" "$ROOTFS/usr/local/bin/adb-connect"
  ln -sfn "$BIN/cdp-connect" "$ROOTFS/usr/local/bin/cdp-connect"
  ln -sfn "$BIN/cdp.mjs" "$ROOTFS/usr/local/bin/cdp"
fi

# rish/dex из установленного Shizuku APK (если ещё нет)
if [ ! -f "$BIN/rish_shizuku.dex" ] && /system/bin/cmd package list packages 2>/dev/null | grep -q '^package:moe.shizuku.privileged.api$'; then
  "$BIN/extract-rish.sh" "$BIN" || true
fi

echo "Установлено."
echo "Команды: dsh-start, dsh-stop, dsh-restart, dsh-open, dsh-status, dsh-url, dsh-logs, rsh"
