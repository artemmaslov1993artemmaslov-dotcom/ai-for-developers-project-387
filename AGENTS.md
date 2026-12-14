# AGENTS.md

Учебный проект Хекслета «Календарь звонков»: сервис бронирования мероприятий (аналог Calendly). MVP реализован: Владелец календаря создаёт Тип мероприятия, Гость выбирает свободный слот в ближайших 14 днях и оформляет Бронирование без регистрации.

## Устройство

Монорепозиторий, npm workspaces:

- `api/` — контракт API на TypeSpec (`main.tsp`) → OpenAPI (`tsp compile`) → клиентский SDK (`@hey-api/openapi-ts`). Генерация: `mise run generate`. Артефакты `api/tsp-output/` и `api/src/client/` в git не коммитятся и не редактируются руками: при изменении контракта сначала правится TypeSpec, затем выполняется генерация. Для Fastify отдельного серверного генератора нет, сервер реализуется по контракту.
- `server/` — бекенд на Fastify и PostgreSQL, Node.js 24 запускает TypeScript напрямую (только erasable syntax). Точка входа `src/index.ts`, приложение `src/app.ts`, тесты `src/*.test.ts` (Vitest). Строка подключения — в `DATABASE_URL`; миграции из `server/migrations/` применяются при старте. Без `DATABASE_URL` сервер использует хранилище в памяти (`src/inMemoryRepository.ts`), поэтому образ запускается без внешней БД. Серверные тесты поднимают PostgreSQL через Testcontainers, поэтому нужен запущенный Docker.
- `web/` — фронтенд Vite + React + Mantine. Dev-сервер проксирует `/api` на `localhost:3000`. API вызывается только через сгенерированный SDK из `@calendar/api`.
- `e2e/` — браузерные тесты Playwright. Поднимают настоящий `server/src/e2eServer.ts` (Fastify + PostgreSQL в Testcontainers) и Vite dev-сервер, ходят в API через прокси `/api`; ответы API не подменяются. E2E-код типизируется корневым `tsconfig.e2e.json` (`npm run typecheck:e2e`).

## Команды

Всё через mise (версии Node.js и hk зафиксированы в `mise.toml`):

- `mise run setup` — установка зависимостей + генерация SDK (первый запуск после клона).
- `mise run dev-server` / `mise run dev-web` — бекенд :3000 / фронтенд :5173 (нужны оба).
- `mise run test-e2e` — браузерный E2E на Playwright (Chromium). Нужны Docker, свободные порты 3000 и 5173 и браузер: `npx playwright install chromium` (в CI — `npx playwright install --with-deps chromium`).
- `mise run check` — все проверки: oxlint, oxfmt --check, tsc, тесты, E2E. Эту же команду вызывает GitHub Actions (`.github/workflows/check.yml`). Перед коммитом должна быть зелёной.
- `mise run test`, `mise run lint`, `mise run typecheck`, `mise run build` — по отдельности.
- `hk check --all` — проверки git-хуков по всем файлам; `hk fix` — автоисправления.

## Правила

- Коммиты — Conventional Commits, одна строка: `type(scope): описание` (feat, fix, chore, docs, ci, refactor, test). Проверяется хуком commit-msg. Без упоминаний ИИ в сообщениях.
- Коммит реализации ссылается на тикет, который он закрывает: `feat(calendar): запись на свободный слот (#12)`. GitHub превращает номер в ссылку, и по истории видно, какой коммит какую задачу делал.
- Генерируемые пути (`api/tsp-output/`, `api/src/client/`, `playwright-report/`, `test-results/`) в git не коммитятся и руками не правятся. E2E-артефакты Playwright создаются заново при каждом прогоне. `CHANGELOG.md` генерируется release-please и не форматируется oxfmt.
- Хуки ставятся локально: `hk install --mise`.
- `.github/workflows/hexlet-check.yml` не редактировать и не удалять (требование Хекслета). Файлы в `.github/` исключены из форматирования oxfmt.
- TypeScript зафиксирован на 5.9.x: `@hey-api/openapi-ts` использует JS API TS 5.x, с typescript@7 генерация падает. Не обновлять major без проверки `mise run generate`.
- Линтер/форматтер — oxlint/oxfmt (конфиги `.oxlintrc.json`, `.oxfmtrc.json`), версии из package-lock, в хуках вызываются через npx.

## Agent skills

### Трекер задач

Задачи и спецификации хранятся в GitHub Issues этого репозитория ([ai-for-developers-project-387](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues)); для операций используется `gh`. Спецификация и задачи первого этапа остались в [ai-for-developers-project-386](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues). См. `docs/agents/issue-tracker.md`.

### Метки triage

Используются пять стандартных канонических меток. См. `docs/agents/triage-labels.md`.

### Документация предметной области

Одноконтекстная структура: `GLOSSARY.md` в корне репозитория и каталог `docs/adr/`. См. `docs/agents/domain.md`.

### Реализация спецификации

Спецификация [#9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/9) реализована скиллом `/implement-spec`. Интеграционные ветки, ревью-правки и merge-коммиты перечислены в `docs/agents/implement-spec.md`.

### GitHub-агент

Комментарий `/oc` или `/opencode` в issue или PR запускает [`.github/workflows/opencode.yml`](.github/workflows/opencode.yml) с моделью `opencode-go/deepseek-v4.1-flash`. Ключ хранится в GitHub Secrets как `OPENCODE_API_KEY`. Сессии агента не публикуются через `share`: в интерактивном и triage-воркфлоу задано `share: false`. Скиллы для чистого раннера лежат в `.opencode/skills/`: `to-spec`, `to-tickets`, `implement-spec`, `tdd`, `code-review`, `codebase-design`. События, права и примеры команд описаны в README, раздел «Агент в GitHub Actions».

Новые обращения автоматически разбирает [`.github/workflows/opencode-triage.yml`](.github/workflows/opencode-triage.yml) на событие `issues: [opened]`. Он запускается только для доверенных авторов, пропускает issues с меткой `ready-for-agent` и оставляет разбор с меткой `needs-info`, `needs-triage` или `ready-for-human`. Канонические метки перечислены в `docs/agents/triage-labels.md`.

### Ревью pull request

- Каждый PR проверяет [`.github/workflows/opencode-review.yml`](.github/workflows/opencode-review.yml): независимый read-only ревьюер читает `REVIEW.md`, diff, спецификацию, тикеты, подтверждение и результаты CI, затем публикует общий комментарий. Ревью не правит код.
- Шаблон PR — [`.github/pull_request_template.md`](.github/pull_request_template.md): проверки, риск, откат, связанные issue и `Closes`.
- Интерактивный агент ограничен 3 запусками на PR; счётчик читает всю историю Actions с пагинацией и учитывает прошлые попытки текущего запуска при Re-run. Проверка идёт до вызова модели, причина `limit_exhausted` публикуется с SHA и ссылкой на лог.
- Отдельный шаг без модели публикует причины отказа `timeout`, `infra` и `agent_failed` с SHA и ссылкой на лог; на публикацию оставлено время (шаг агента 50 минут, задание 60 минут).
- Ветка `main` защищена: слияние только через PR после успешных `check` и `verify-pr`, обход администратором отключён.
- [`REVIEW.md`](REVIEW.md) содержит критерии календаря для ревьюера.
- Задание `verify-pr` в [`check.yml`](.github/workflows/check.yml) проверяет точный head SHA PR и сохраняет Playwright trace в артефакт.
- Коммиты агента — Conventional Commits; после мержа release-please собирает release-PR.

### Аудит по расписанию

[`.github/workflows/opencode-audit.yml`](.github/workflows/opencode-audit.yml) запускается по `schedule` и `workflow_dispatch`. Read-only агент [`auditor`](.opencode/agents/auditor.md) читает отчёт Lighthouse или учебный отчёт, ищет дубль по `AUDIT-FINDING` и создаёт issue только при новой находке. Отчёты лежат в игнорируемом `audit/`, артефакт — `audit-<run_id>`. Учебные находки помечаются `audit-demo`, реальные — `audit`; обе остаются входящими с `needs-triage`.
