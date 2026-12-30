# Заметки по окружению

Устройство: Xiaomi Poco F5 (`marble`, 23049PCD8G), HyperOS OS3.0 (V816),
Android 15 (SDK 35), arm64-v8a, 6 CPU, 10 GiB RAM, диск 225 ГБ (≈112 ГБ свободно).

## Уровни доступа (проверено)

| Уровень | Что может |
|---|---|
| `root@localhost` в Debian proot | файловая система Debian, apt, node 24, python 3.13, git, curl — на Android прав не даёт (виртуальный root) |
| Termux (uid 361) | песочница Termux, 84 команды Termux:API, виджеты, уведомления |
| Shizuku shell (uid 2000, `rsh`) | реальные ADB-права: `am`, `pm grant/revoke`, `appops`, `settings put`, `input`, `uiautomator`, `screencap`, `dumpsys`, `logcat`, `svc`, `wm`, `content`, whitelist Doze |
| Root Android | недоступен: bootloader locked (`ro.boot.flash.locked=1`, `verifiedbootstate=green`), нет `su`, `ro.debuggable=0`, SELinux Enforcing |

## Что проверено в работе

- `rsh -c 'id'` → `uid=2000(shell)`.
- `settings put global ...` — запись/чтение/удаление работают.
- `screencap -p /sdcard/x.png`, `uiautomator dump /sdcard/x.xml` — работают.
- `input tap/swipe/keyevent` — работают (использовались для установки APK).
- `pm install` — заблокирован MIUI (`INSTALL_FAILED_USER_RESTRICTED`), поэтому
  плагины ставились через UI: `am start` интента установки + нажатия.
- `termux-battery-status`, `termux-toast`, `termux-notification` — проверены.
- Doze whitelist и appops фона выставлены для Termux, Termux:API,
  Termux:Widget, Termux:Boot, Shizuku; standby-bucket Shizuku = EXEMPTED.

## Установленные версии на момент сессии

- Termux 0.118.1 (GitHub-сборка), Shizuku 13.6.0
- Termux:Widget 0.15.0, Termux:API 0.54.1, Termux:Boot 0.8.1
- DSH 0.4.0-rc.1 (`dsh web --no-open --port 8080`) внутри Debian 13 trixie
- Node 24.24.0, Python 3.13.5, git 2.47.3, curl 8.14.1

## Переносимость

Все скрипты используют `$HOME`/`$PREFIX`. `rish_shizuku.dex` не хранится в
репозитории — его извлекает `bin/extract-rish.sh` из установленного Shizuku APK
(после `chmod 400` для Android 14+).
