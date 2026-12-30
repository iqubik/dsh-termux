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

## OCR и Chrome DevTools (добавлено 2026-12-30)

- `apt install tesseract-ocr tesseract-ocr-rus` → `phone-ocr` читает текст со
  скриншота; временный снимок в `/sdcard/dsh-ocr-<pid>-<ns>.png` удаляется
  после OCR (`PHONE_OCR_FILE` задаёт постоянный путь).
- Локальный adb: `apt install adb`; спаривание через «Отладка по Wi‑Fi» →
  `adb pair 127.0.0.1:<порт_пары> <6-значный код>`, затем
  `adb connect 127.0.0.1:<порт>` (на этой сессии — 38865). После спаривания
  `adb devices` показывает `127.0.0.1:<порт> device`, `adb shell id` → uid 2000.
- 30.12.2026: порт wireless debugging изменился после паузы (38865 → 38239);
  `adb-connect`/`cdp-connect` находят актуальный порт `adbd` (uid 2000) через
  Shizuku по `/proc/net/tcp{,6}` и сами делают `adb connect`; если Shizuku
  недоступен, порт ищется сканированием localhost и запоминается в
  `/tmp/dsh-adb-port`, затем скрипт пытается открыть MainActivity Shizuku.
  Если при работающем Shizuku беспроводная отладка выключена
  (`adb_wifi_enabled=0`), скрипт включает её и ждёт появления порта. Ручной
  `adb connect` нужен только при первом спаривании или сбросе ключей.
- CDP: `cdp-connect` (то же, что `adb forward tcp:9222 localabstract:chrome_devtools_remote`),
  затем `cdp list` / `cdp eval <tab> <js>`. В `/json/list` видно 18 вкладок
  Chrome, включая `http://127.0.0.1:8080/` (DSH). Это уровень DOM/JS, а не
  только координаты. MIUI всё так же блокирует `pm install`.
