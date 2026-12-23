# Приватность karamaExplorer

karamaExplorer обрабатывает сведения о процессах, оборудовании, подключениях и загрузке ресурсов локально. Программа не отправляет разработчику список приложений, историю использования или данные о компьютере. Телеметрии использования и автоматической отправки аварийных отчётов нет.

## Локальные файлы

Настройки находятся в пользовательском профиле `dev.karama.explorer`. Запись истории выключена по умолчанию. После явного включения история сохраняется на диске; отключение записи сохраняет ранее записанные данные. Очистка истории доступна в настройках.

Диагностические журналы и созданные пользователем дампы памяти остаются локальными. Перед ручной публикацией диагностических материалов нужно проверить их содержимое: дамп может включать данные выбранного процесса, а журнал — пути и сведения об оборудовании.

## Обновления и установка

Обновления устанавливаются только вручную из [репозитория karamaExplorer](https://github.com/supertart/karamaExplorer/releases). Пользователь выбирает новый выпуск и запускает его установку.

Переносимая программа и EXE-установщик не скачивают программные компоненты при обычном запуске. Командный установочный скрипт обращается к GitHub, чтобы получить установщик и контрольные суммы выбранного выпуска. Это действие запускается пользователем; скрипт не отправляет личные сведения.

Пакет PawnIO 2.2.0 встроен в EXE. Его установка возможна только после выбора пользователя: галочкой установщика, отдельным параметром команды или подтверждением в программе. Чтение аппаратных датчиков также включается явно. Проверка подписи пакета использует локальный кэш Windows и не загружает сертификаты или списки отзыва; если проверка невозможна, установка останавливается. Удаление приложения сохраняет общий драйвер PawnIO.

Запущенные пользователем через «Новую задачу» программы работают по собственным правилам. Системные службы Windows также могут выполнять свои сетевые действия. karamaExplorer не является сетевым экраном.

## English

Process, hardware, connection and resource information is processed locally. karamaExplorer does not send its developer your application list, usage history or computer data. There is no usage telemetry or automatic crash-report upload.

Settings use the `dev.karama.explorer` profile. History is off by default and stays on disk after explicit opt-in. Diagnostic logs and user-created memory dumps remain local; review their contents before manually sharing them.

Updates are installed manually from this repository's releases. The portable app and offline setup executable do not download program components during normal operation. The user-invoked PowerShell installation script downloads the selected setup executable and checksums from GitHub without uploading personal information. Windows services and applications launched by the user retain their own network behavior.

PawnIO 2.2.0 is embedded in the EXE. Installation requires explicit opt-in through setup, a command switch or an in-app confirmation. Hardware readings are enabled explicitly. Package signature validation uses only the local Windows trust cache and fails closed if validation is unavailable. The shared driver is kept when the app is uninstalled.
