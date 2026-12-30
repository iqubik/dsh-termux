# DSH на Termux (Android 15 / HyperOS)

Скрипты для управления **DeepSeek Harness (DSH) Web** на телефоне: DSH работает
внутри Debian `proot-distro` на Termux, а управление — из Termux, уведомления
шторки, виджетов Termux:Widget и автозапуска Termux:Boot.

Дополнительно — обёртка `rsh` для командной оболочки **Shizuku** (ADB-shell,
uid 2000), через которую можно управлять телефоном: запускать activity,
нажимать (`input tap`), читать UI (`uiautomator dump`), делать скриншоты.

## Состав

| Файл | Назначение |
|---|---|
| `bin/dsh-ctl` | главный скрипт: `start/stop/restart/open/status/url/logs`; запускает `dsh web` в Debian proot, хранит ссылку-приглашение (token) в `~/dsh-entry-url`, шлёт уведомление с кнопками |
| `bin/rsh` | оболочка Shizuku (`rish` wrapper): `rsh -c 'id'` → `uid=2000(shell)` |
| `bin/extract-rish.sh` | достаёт `rish` и `rish_shizuku.dex` из установленного Shizuku APK (бинарники в репозиторий не входят) |
| `bin/download-termux-plugins.sh` | скачивает GitHub-сборки Termux:Widget / Termux:API / Termux:Boot и сверяет SHA-256 |
| `bin/install-termux-plugins` | ставит плагины через UI (работает без Shizuku) |
| `bin/shizuku-install-plugins` | ставит плагины молча через Shizuku (`pm install`; на MIUI блокируется) |
| `bin/phone-ocr` | снимок экрана через `rsh` во временный файл + OCR (Tesseract, `rus+eng`) → текст в stdout |
| `bin/adb-connect` | находит текущий порт wireless adb через Shizuku, подключает adb (при необходимости открывает приложение Shizuku) |
| `bin/cdp-connect` | проброс Chrome DevTools с телефона на `127.0.0.1:9222`; при отсутствии adb-устройства сам вызывает `adb-connect` |
| `bin/cdp.mjs` | мини-CLI над Chrome DevTools Protocol: `version`, `list`, `eval <tab> <js>` |
| `shortcuts/`, `shortcuts/tasks/` | скрипты для Termux:Widget: `DSH-OPEN`, `DSH-START`, `DSH-STOP`, `DSH-RESTART`, `DSH-STATUS`, `DSH-LOG` |
| `termux/boot/50-dsh.sh` | автозапуск сервера при загрузке (Termux:Boot) |
| `install.sh`, `uninstall.sh` | установка/удаление |
| `docs/NOTES.md` | заметки по окружению и уровню контроля |

## Как это работает

1. `dsh-ctl start` вызывает `proot-distro login debian` и внутри контейнера
   находит `dsh` (кэш `~/.npm/_npx/*/node_modules/@deepseek-ai/dsh/lib/bin.js`
   или `dsh` в PATH) и запускает `dsh web --no-open --port 8080`.
2. Вывод сервера пишется в `~/dsh-web.log`; из него извлекается
   `http://127.0.0.1:8080/?token=...` и сохраняется в `~/dsh-entry-url`
   (токен нужен для первичного входа в браузере; cookie-сессия живёт 30 дней
   и переживает рестарт сервера).
3. Если установлены Termux:API — показывается постоянное уведомление
   «DSH Web» с кнопками **Open / Restart / Stop**.
4. Скрипты из `shortcuts/` дают ярлыки для виджета Termux:Widget.

## Требования

- Termux из **GitHub** (не Play Store) + `proot-distro` + Debian 13 (trixie).
- Внутри Debian: Node.js 24 и `@deepseek-ai/dsh` (в кэше `npx` или глобально).
- Termux-плагины (совместимы именно с GitHub-сборкой Termux):
  `Termux:Widget`, `Termux:API`, `Termux:Boot`.
- Для `rsh`: приложение **Shizuku**, запущенное через «Беспроводную отладку».
- `allow-external-apps = true` в `~/.termux/termux.properties`
  (нужно для установки APK через UI и открытия файлов из других приложений).

## Установка

```bash
# в Termux
pkg install proot-distro unzip curl
git clone https://github.com/iqubik/dsh-termux.git ~/dsh-termux
cd ~/dsh-termux
bash install.sh
```

`install.sh` раскладывает скрипты в `~/bin`, `~/.shortcuts`, `~/.termux/boot`,
делает симлинки команд в `$PREFIX/bin` (и в `/usr/local/bin` Debian-контейнера,
если он есть), создаёт динамические ярлыки Termux:Widget и, если установлен
Shizuku, извлекает `rish_shizuku.dex`.

Запускать `install.sh`/`uninstall.sh` нужно из Termux: изнутри Debian
`$HOME` равен `/root`, поэтому скрипты откажутся работать, чтобы не разложить
файлы не туда.

## Использование

```bash
dsh-start      # запустить DSH (если ещё не запущен)
dsh-status     # статус, PID и ссылка для входа
dsh-url        # только ссылка с токеном
dsh-restart    # перезапустить
dsh-stop       # остановить
dsh-open       # открыть ссылку для входа в браузере
dsh-logs       # последние строки лога
adb-connect    # восстановить adb-соединение (найти актуальный порт adbd)
rsh -c 'id'    # ADB-shell через Shizuku (uid 2000)
```

> Команды `dsh-start/stop/restart/open` не работают изнутри Debian (`root@localhost`) —
> их нужно запускать из Termux или через уведомление/ярлык/`dsh-ctl`.
> `dsh-status`, `dsh-url`, `dsh-logs` работают и в Debian.

### Виджет и уведомления

- После `bash install.sh` в Termux:Widget будут динамические ярлыки
  `DSH-OPEN`, `DSH-START`, `DSH-STOP`, `DSH-RESTART`, `DSH-STATUS`, `DSH-LOG`
  (долгое нажатие на иконку Termux:Widget → закрепить на рабочий стол) либо
  добавьте виджет на рабочий стол и выберите скрипты.
- Кнопка **Restart** в уведомлении перезапускает сервер (страница обновится).

## Shizuku и rsh

```bash
./bin/extract-rish.sh          # достать rish_shizuku.dex из Shizuku APK
rsh -c 'id'                    # uid=2000(shell)
rsh -c 'input tap 540 1110'    # нажатие по координатам
rsh -c 'uiautomator dump /sdcard/ui.xml'
rsh -c 'am start --user 0 -a android.settings.SETTINGS'
```

`rsh` работает и из Termux, и из Debian. После перезагрузки телефона Shizuku
нужно запустить заново (беспроводная отладка); без root автозапуск Shizuku
недоступен.

## OCR (скриншоты → текст)

В Debian: `apt install tesseract-ocr tesseract-ocr-rus`, затем

```bash
phone-ocr                 # снять экран и распознать (rus+eng)
phone-ocr eng             # другой набор языков
```

Снимок делается через `rsh -c 'screencap -p /sdcard/dsh-ocr.png'`.

## ADB и Chrome DevTools (CDP)

Настоящий локальный adb поднимается через ту же «Беспроводную отладку».
В Debian: `apt install adb`.

1. Настройки → Для разработчиков → **Отладка по Wi‑Fi** (вкл).
2. «Подключить устройство с помощью кода подключения» → на экране код и порт.
3. В Debian:

```bash
adb pair 127.0.0.1:<порт_пары> <код>
adb connect 127.0.0.1:<порт_из_строки_IP-адрес_и_порт>
cdp-connect                # adb forward tcp:9222 localabstract:chrome_devtools_remote
cdp version
cdp list
cdp eval 127.0.0.1:8080 'document.title'
```

Если соединение потеряно (порт беспроводной отладки сменился после паузы или
перезапуска), `cdp-connect` сам вызовет `adb-connect`: скрипт через Shizuku
читает `/proc/net/tcp{,6}`, находит слушающий сокет `adbd` (uid 2000) и делает
`adb connect`. Если Shizuku недоступен, скрипт ищет порт сканированием
localhost и запоминает удачный в `/tmp/dsh-adb-port`; затем при необходимости
пытается открыть MainActivity Shizuku. Если при работающем Shizuku
беспроводная отладка выключена, скрипт включает `adb_wifi_enabled=1`, ждёт порт
`adbd` и подключается. Ручной `adb connect` нужен только при первом спаривании
или сбросе adb-ключей.

Это даёт CDP: DOM, JS-eval, навигацию, куки и сеть внутри Chrome на телефоне —
в том числе для вкладки с DSH Web UI (раньше `uiautomator` видел только
адресную строку Chrome). Порт `adb connect` меняется после перезагрузки —
смотри строку «IP-адрес и порт» на экране беспроводной отладки.

## Безопасность

- **Токен DSH** хранится в `~/dsh-entry-url` и дублируется в `~/dsh-web.log`;
  оба файла создаются с правами `600` (лог содержит токен текущего процесса).
  Не пересылай их и не делай мир читаемыми.
- **APK-плагины** скачиваются только по HTTPS и сверяются с закреплёнными
  SHA-256; при несовпадении загрузка прерывается, а установщики повторно
  проверяют хеш перед установкой. При смене версий плагинов хеши нужно обновить.
- **`rish_shizuku.dex`** должен быть не доступен для записи (`chmod 400`):
  `rsh` откажется запускаться с записываемым dex.
- **CDP** пробрасывается только на `127.0.0.1:9222` через `adb forward`;
  `cdp eval` выполняет произвольный JS в выбранной вкладке Chrome.
- **`phone-ocr`** по умолчанию снимает экран во временный файл
  `/sdcard/dsh-ocr-<pid>-<ns>.png` и удаляет его после распознавания.
  `PHONE_OCR_FILE` должен быть абсолютным путём только из `A-Za-z0-9._/-`;
  такой файл остаётся на диске.
- **Валидация**: `DSH_PORT`, `CDP_PORT`, имя proot-контейнера и аргумент
  `dsh-ctl logs` проверяются перед использованием; пути, уходящие в
  `rsh -c`, экранируются/ограничиваются.

## Ограничения

- **Нет root**: bootloader locked, `su` отсутствует. `root` в Debian proot —
  виртуальный.
- На **MIUI/HyperOS** `pm install` через shell блокируется
  (`INSTALL_FAILED_USER_RESTRICTED`) — установка APK идёт через UI-диалог
  (кнопки жмутся через `rsh -c 'input tap ...'`).
- Нет доступа к приватным данным других приложений (SELinux/песочница).
- После перезагрузки Shizuku стартует вручную; DSH-сервер поднимается
  автоматически через Termux:Boot.
