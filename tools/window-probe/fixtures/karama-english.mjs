// Derive the English gallery's fictional Windows descriptions from the shared
// showcase fixture. History samples and hardware data remain unchanged.
// Usage: node tools/window-probe/fixtures/karama-english.mjs <output.json>
import assert from "node:assert/strict";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const source = fileURLToPath(new URL("karama-showcase.json", import.meta.url));
assert(process.argv[2], "An output JSON path outside the source fixture is required");
const output = resolve(process.argv[2]);
assert(output.toLowerCase().endsWith(".json"), "The output path must name a JSON file");
assert.notEqual(output.toLowerCase(), source.toLowerCase(), "Keep the shared showcase fixture unchanged");
const labels = new Map([
  ["Диспетчер сеансов Windows", "Windows Session Manager"],
  ["Процесс выполнения клиент-сервер", "Client Server Runtime Process"],
  ["Службы Windows", "Windows Services"],
  ["Узел служб Windows", "Service Host"],
  ["Диспетчер окон рабочего стола", "Desktop Window Manager"],
  ["Проводник Windows", "Windows Explorer"],
  ["Поиск Windows", "Windows Search"],
  ["Окно консоли", "Console Window Host"],
  ["Кэширование DNS и регистрация имени компьютера.", "Caches DNS records and registers the computer name."],
  ["Обновление IP-адресов и записей DNS.", "Updates IP addresses and DNS records."],
  ["Управление событиями и журналами Windows.", "Manages Windows events and logs."],
  ["Автоматический запуск задач по расписанию.", "Runs scheduled tasks automatically."],
  ["Управление темами оформления.", "Manages visual themes."],
  ["Обработка звука в приложениях Windows.", "Processes audio for Windows applications."],
  ["Фоновая передача файлов через сеть.", "Transfers files in the background."],
  ["Поиск и установка обновлений Windows.", "Finds and installs Windows updates."],
  ["Очередь печати и взаимодействие с принтерами.", "Manages print jobs and printer communication."],
  ["Индексирование файлов и другого содержимого.", "Indexes files and other content."],
  ["Поддержка производительности системы.", "Supports system performance."],
  ["Защита от вредоносного программного обеспечения.", "Provides protection against malicious software."],
  ["Общий доступ к файлам и принтерам.", "Provides file and printer sharing."],
  ["Канал проверки подлинности пользователей и служб.", "Provides authentication for users and services."],
  ["Удалённое управление параметрами реестра.", "Manages registry settings remotely."],
  ["Используется Диспетчер задач Windows.", "Windows Task Manager is in use."],
]);
const fixture = JSON.parse(readFileSync(source, "utf8"), (_key, value) => {
  if (typeof value !== "string" || !/[А-Яа-яЁё]/u.test(value)) return value;
  assert(labels.has(value), `Missing English fixture label: ${value}`);
  return labels.get(value);
});
fixture.settings.language = "en-US";
mkdirSync(dirname(output), { recursive: true });
writeFileSync(output, JSON.stringify(fixture, null, 2) + "\n");
console.log(JSON.stringify({ fixture: output, language: "en-US", fictional: true }));
