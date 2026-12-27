# Галерея karamaExplorer

[English screenshots](README.en.md) · **Русский** · [О проекте](../README.ru.md)

Снимки сделаны с собранного приложения через собственный оконный пробник. Для публикации использованы демонстрационные данные из `tools/window-probe/fixtures/karama-showcase.json`, а не данные компьютера владельца проекта. История показана после явного включения записи. Изображения демонстрируют интерфейс и не заменяют проверки на живых данных Windows.

## Процессы

![Процессы и графики нагрузки](screenshots/processes-dark.png)

## Производительность

![Показатели производительности](screenshots/performance-dark.png)

## Службы

![Список служб](screenshots/services-dark.png)

## Автозагрузка

![Элементы автозагрузки](screenshots/startup-light.png)

## Сеть

![Сетевые подключения](screenshots/network-light.png)

## История

![История на демонстрационных данных после включения записи](screenshots/history-dark.png)

## Настройки

![Запись истории выключена в настройках по умолчанию](screenshots/settings-light.png)

## Согласие на аппаратные датчики

Перед включением показаны название PawnIO 2.2.0, назначение и условия установки. Отмена сохраняет датчики выключенными.

![Подтверждение включения датчиков через PawnIO](screenshots/sensors-consent-dark.png)

## О программе

![Собственный логотип и сведения о karamaExplorer](screenshots/about-light.png)

## Как повторить снимки

Используйте `node scripts/ui-shots.mjs karama-showcase tools/window-probe/steps/karama-showcase.json --fixture tools/window-probe/fixtures/karama-showcase.json --language ru-RU --executable <path-to-exe> --probe <path-to-window-probe>`. Оконный пробник собирается командой `cargo build --release -p argus-window-probe --features capture`. Скрипт использует отдельный тестовый профиль, не активирует окно и проверяет результаты аудита интерфейса.
