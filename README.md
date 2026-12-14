# Календарь звонков

[![hexlet-check](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/actions/workflows/hexlet-check.yml/badge.svg)](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/actions)

Сервис бронирования мероприятий (аналог Calendly). Приложение перенесено из предыдущего проекта «Календарь звонков» вместе с тестами, линтерами, воркфлоу и настройками агентов.

Учебный проект Хекслета: https://ru.hexlet.io/programs/ai-for-developers
Как это должно работать: https://files.hexlet.app/a/2ipc5m

## Приложение

Работающее приложение: **https://call-calendar-386-nkbo.onrender.com** — публичный деплой из предыдущего проекта (Render, план free). Проверка живости: https://call-calendar-386-nkbo.onrender.com/api/health.

Если ссылка недоступна (бесплатный сервис Render засыпает после 15 минут без запросов — первый запрос может занять до минуты), запустите приложение локально:

```bash
git clone https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387.git
cd ai-for-developers-project-387
mise install
mise run setup
mise run dev-server # бекенд на http://localhost:3000
mise run dev-web    # фронтенд на http://localhost:5173
```

Либо соберите Docker-образ и запустите одним процессом:

```bash
docker build -t call-calendar .
docker run --rm -e PORT=8080 -p 8080:8080 call-calendar
```

Приложение будет доступно на `http://localhost:8080`, проверка живости — `/api/health`.

## Стек

- TypeScript, монорепозиторий npm workspaces
- `server/` — Fastify, Node.js 24
- `web/` — Vite + React + Mantine
- `api/` — TypeSpec → OpenAPI → клиентский SDK (`@hey-api/openapi-ts`)
- Проверки: Vitest, oxlint, oxfmt, tsc; окружение и задачи — mise, git-хуки — hk

## Установка

Требуется [mise](https://mise.jdx.dev/) (например, `winget install jdx.mise` на Windows). Версии Node.js и hk установятся автоматически из `mise.toml`.

```bash
git clone https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387.git
cd ai-for-developers-project-387
mise install
mise run setup
hk install --mise # git-хуки: линтер на pre-commit, Conventional Commits на commit-msg
```

## Запуск

Для локальной разработки с PostgreSQL задайте `DATABASE_URL` со строкой подключения; миграции и начальное наполнение единственного Владельца календаря применяются автоматически при старте. Без `DATABASE_URL` сервер запускается с хранилищем в памяти — этого достаточно для Docker и демо-деплоя.

В двух терминалах:

```bash
mise run dev-server # бекенд на http://localhost:3000
mise run dev-web    # фронтенд на http://localhost:5173, проксирует /api на бекенд
```

Проверки одной командой (локально и в GitHub Actions): `mise run check`. Рабочие команды и правила — в [AGENTS.md](AGENTS.md).

## Docker

Образ собирается из корня репозитория и запускает API и собранный фронтенд одним процессом. Порт берётся из `PORT`.

```bash
docker build -t call-calendar .
docker run --rm -e PORT=8080 -p 8080:8080 call-calendar
```

Приложение будет доступно на `http://localhost:8080`, проверка живости — `/api/health`. `DATABASE_URL` в контейнере не нужен: без него сервер использует хранилище в памяти.

## Деплой на Render

Публичная ссылка https://call-calendar-386-nkbo.onrender.com — это сервис `call-calendar-386-nkbo`, созданный из репозитория первого проекта. Текущий репозиторий содержит ту же конфигурацию Render MCP в [`opencode.json`](opencode.json), поэтому новый сервис можно создать из него по `Dockerfile` тем же способом.

Подключение MCP:

1. Создайте API key в Render: Dashboard → Account Settings → API Keys.
2. Выставьте переменную окружения `RENDER_API_KEY` в своей оболочке (в файлы репозитория ключ не записывайте).
3. Перезапустите OpenCode и проверьте `/mcps` или `opencode mcp list` — сервер `render` должен быть подключён.

### Хранение данных

В деплое `DATABASE_URL` не задан, поэтому данные хранятся в памяти процесса. После перезапуска, редеплоя или засыпания бесплатного сервиса Render (после 15 минут без запросов) созданные Типы мероприятий и Бронирования сбрасываются. Для постоянного хранения задайте `DATABASE_URL` на PostgreSQL и примените миграции из `server/migrations/` — сервер делает это при старте.

## Релизы

Версия проекта — поле `version` в корневом `package.json`. На каждый push в `main` workflow [`.github/workflows/release-please.yml`](.github/workflows/release-please.yml) запускает [release-please](https://github.com/googleapis/release-please), который по Conventional Commits готовит release-PR: обновляет `CHANGELOG.md` и версию в `package.json`. Версию поднимают `feat` (minor) и `fix` (patch), а вместе с ним `perf` и обновления зависимостей; остальные типы версию не меняют, и попадают ли они в CHANGELOG, решают настройки release-please по умолчанию (служебные `chore`, `ci`, `docs`, `refactor`, `test`, `build`, `style` скрыты). Merge этого PR создаёт git-тег и GitHub Release; вручную версию поднимать не нужно.

Workflow запрашивает у `GITHUB_TOKEN` права `contents: write` и `pull-requests: write`. Чтобы release-PR создавался, в настройках репозитория (Settings → Actions → General → Workflow permissions) должно быть разрешено «Allow GitHub Actions to create and approve pull requests».

## Агент в GitHub Actions

В репозитории подключён [OpenCode](https://opencode.ai/docs/github/) через GitHub App: комментарий с командой запускает агента в Actions, а ответ появляется комментарием в issue или PR. Workflow — [`.github/workflows/opencode.yml`](.github/workflows/opencode.yml).

- **События:** `issue_comment` и `pull_request_review_comment`, только `types: [created]`. Редактирование комментария повторный запуск не вызывает.
- **Команды:** `/oc` и `/opencode`; в workflow они заданы явно через `mentions: /opencode,/oc`. Пример: `/oc explain this issue` или `/oc запусти скилл to-spec по обсуждению этого issue`.
- **Публикация сессий:** сессии агента не публикуются через `share`: в `opencode.yml` и `opencode-triage.yml` явно задано `share: false`, ссылка на сессию `opencode.ai` в комментариях не появляется. Авторевью и аудит запускаются через `opencode run` без публикации share. Решение принято, потому что в сессию может попасть контекст задачи.
- **Автор:** только `OWNER`, `MEMBER` или `COLLABORATOR`; комментарии ботов игнорируются. Команда недоверенного автора не запускает агента, поэтому fork-PR не получает секреты и ключ модели.
- **Модель:** `opencode-go/deepseek-v4.1-flash` (OpenCode Go). Ключ хранится только в GitHub Secrets под именем `OPENCODE_API_KEY` (Settings → Secrets and variables → Actions); в репозитории и логах его нет.
- **Назначение:** объяснить issue, собрать спецификацию и тикеты, реализовать изменения по спецификации.
- **Результаты:** ответ комментарием в issue или PR, прогон — в [Actions](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/actions/workflows/opencode.yml). Если агент меняет код, он работает в ветке и открывает PR.
- **Права:** `contents: read`, `id-token: write`, `issues: write`, `actions: read`, `pull-requests: write`; checkout с `persist-credentials: false`. Переменная `GH_TOKEN` даёт скиллам `gh` доступ к GitHub Issues и позволяет опубликовать отчёты `limit_exhausted` и причину отказа агента в PR.
- **Скиллы:** `.opencode/skills/` — `to-spec`, `to-tickets`, `implement-spec`, `tdd`, `code-review`, `codebase-design`. Настройки трекера и предметной области — в `docs/agents/` и `AGENTS.md`, они попадают на раннер вместе с кодом.
- **Ограничения:** шаг `Run OpenCode` ограничен 50 минутами при таймауте задания 60 минут, параллельные запуски по одному issue/PR ограничены `concurrency`, доступ к каталогам вне репозитория запрещён (`external_directory: deny` в `opencode.json`).

### Автотриаж новых обращений

Новые issues разбирает отдельный workflow [`.github/workflows/opencode-triage.yml`](.github/workflows/opencode-triage.yml):

- **Событие:** `issues`, только `types: [opened]`; повторно на редактирование или комментарии не запускается.
- **Автор:** только `OWNER`, `MEMBER` или `COLLABORATOR`; боты игнорируются.
- **Пропуск готовых тикетов:** issues с меткой `ready-for-agent` не разбираются — их уже подготовил `to-tickets`.
- **Задание:** `prompt` просит triage-скилл прочитать `GLOSSARY.md`, `docs/agents/` и `AGENTS.md`, проверить, что уже умеет приложение, не менять код и не создавать спецификацию или тикеты. Если данных мало — задать вопросы и поставить `needs-info`; иначе предложить следующий шаг и поставить `needs-triage` или `ready-for-human`.
- **Права и модель:** `contents: read`, `id-token: write`, `issues: write`, `GH_TOKEN` для `gh`, модель `opencode-go/deepseek-v4.1-flash`, ключ `OPENCODE_API_KEY`; сессии не публикуются (`share: false`).
- **Ограничения:** таймаут 15 минут, `concurrency` по номеру issue.
- **Результат:** комментарий-разбор и метка в новом issue; прогон — в [Actions](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/actions/workflows/opencode-triage.yml).

### Авторевью pull request

Каждый PR проверяет отдельный workflow [`.github/workflows/opencode-review.yml`](.github/workflows/opencode-review.yml):

- **Событие:** `pull_request` для `opened`, `synchronize`, `reopened`, `ready_for_review`; черновики пропускаются.
- **Автор и ветка:** только ветки этого репозитория. Доверенные авторы и боты этого репозитория допускаются, чтобы ревью получал PR от `implement-spec`; PR из fork не запускаются и не получают секрет модели. `pull_request_target` не используется.
- **Как работает:** workflow ставит OpenCode CLI, собирает `REVIEW.md`, diff PR, спецификацию #6, обращение #3 с подтверждением, тикеты #8–#11 и результаты CI в `.review/`, затем запускает обычный `opencode run` с read-only агентом [`.opencode/agents/reviewer.md`](.opencode/agents/reviewer.md). Агент не правит код и не меняет PR.
- **Публикация:** отдельный шаг публикует текст ревью командой `gh pr comment`; результат — общий комментарий в обсуждении PR.
- **Права:** `contents: read`, `issues: read`, `actions: read`, `checks: read`, `statuses: read`, `pull-requests: write`. OIDC не используется.
- **Ограничения:** таймаут 20 минут, `concurrency` отменяет устаревшее ревью того же PR.
- **Критерии:** [`REVIEW.md`](REVIEW.md) — занятый слот, пересечения, соседний интервал, окно 14 дней, `Europe/Moscow`, валидация темы и отсутствие частичной записи.

### Лимит запусков агента на PR

Интерактивный workflow [`.github/workflows/opencode.yml`](.github/workflows/opencode.yml) до вызова модели проверяет бюджет: не более 3 запусков на один PR.

- Счётчик читается из всей истории Actions по `opencode.yml` с пагинацией, а не из комментариев PR; комментарий служит только отчётом.
- Учитывается `run_attempt`: повторный запуск через Re-run тоже расходует попытку. Для текущего запуска в расчёт идут его прошлые попытки (`run_attempt - 1`), поэтому повтор ранее допущенного запуска после трёх команд останавливается.
- Считаются допущенные запросы человека, включая повторные запуски, отмены и таймауты; пропущенные запуски ботов не считаются.
- После исчерпания публикуется `limit_exhausted` с причиной, последним SHA и ссылкой на лог, модель не вызывается. Решение о следующем шаге принимает человек.
- Скрипт проверки — [`.github/scripts/check-agent-budget.sh`](.github/scripts/check-agent-budget.sh). Авторевью в этот бюджет не входит.

### Публикация причин отказа агента

Если шаг агента или подготовка к нему завершились ошибкой, отдельный шаг `Publish agent failure` в `opencode.yml` без вызова модели публикует комментарий с причиной, SHA и ссылкой на лог:

- `timeout` — шаг `Run OpenCode` остановлен по таймауту 50 минут;
- `infra` — сбой до запуска агента или при подготовке запуска (checkout, проверка бюджета, ошибка API);
- `agent_failed` — шаг `Run OpenCode` завершился с ошибкой без таймаута.

Для публикации оставлено время: шаг агента 50 минут, шаг публикации 5 минут при таймауте задания 60 минут. Публикация не зависит от результата checkout: если репозиторий не получен, комментарий отправляется встроенным fallback в workflow. `limit_exhausted` публикует шаг бюджета, а шаг публикации не дублирует уже отправленный комментарий и повторяет его, если отправка не удалась. Скрипт — [`.github/scripts/publish-agent-failure.sh`](.github/scripts/publish-agent-failure.sh).

### Проверка версии PR

В [`.github/workflows/check.yml`](.github/workflows/check.yml) есть задание `verify-pr`:

- checkout точного `github.event.pull_request.head.sha`, а не временного merge-коммита;
- `git rev-parse HEAD` пишется в `pr-head-sha.txt` и сверяется с head SHA;
- Playwright E2E запускается с `--trace on`;
- артефакт `pr-verify-<sha>` содержит `pr-head-sha.txt`, `playwright-report/` и `test-results/`;
- секрет модели в это задание не передаётся.

Перед мержем человек открывает артефакт, сверяет SHA с текущим head PR и проходит основной и соседний сценарии из спецификации.

### Защита main

Ветка `main` защищена правилами репозитория: слияние только через pull request и только после успешных обязательных проверок `check` и `verify-pr` из [`check.yml`](.github/workflows/check.yml), обход правил администратором отключён. Репозиторий публичный, поэтому защита доступна на бесплатном тарифе GitHub; ограничение тарифа не применялось. До успешного CI слияние недоступно (кнопка Merge неактивна, `gh pr merge` отклоняется).

### Шаблон pull request

[`.github/pull_request_template.md`](.github/pull_request_template.md) требует заполнить: что сделано, связанные issue и ссылку на согласование, `Closes`, проверки с прогонами и SHA, риск, откат и влияние на данные. Агент заполняет шаблон в PR реализации.

### Аудит по расписанию

[`.github/workflows/opencode-audit.yml`](.github/workflows/opencode-audit.yml) раз в сутки проверяет приложение и создаёт issue по новой находке.

- **Расписание:** `cron '17 6 * * *'`, `timezone: Europe/Moscow` — ежедневно в 06:17 МСК. GitHub может задержать или пропустить запуск; для сдачи используется ручной запуск.
- **Ручной запуск:** `workflow_dispatch` с режимом `training` или `real`. `training` берёт явно помеченный учебный отчёт с подготовленной находкой, `real` собирает Lighthouse-отчёт по `APP_URL`.
- **Данные:** переменная репозитория `APP_URL` — работающий адрес приложения. Отчёт, контекст и вывод агента складываются в `audit/`; каталог в `.gitignore` и в коммиты не попадает.
- **Артефакт:** `audit-<run_id>` содержит `lighthouse.json`, `context.json` и `agent-output.md`; срок хранения ограничен, поэтому issue ссылается ещё и на прогон.
- **Агент:** read-only [`auditor`](.opencode/agents/auditor.md) читает отчёт, ищет дубль по `AUDIT-FINDING`, создаёт issue только при новой находке. Учебная находка получает метки `needs-triage` и `audit-demo` и остаётся входящим обращением; реальная — `needs-triage` и `audit`.
- **Дубли:** повторный запуск с той же находкой не создаёт issue и не оставляет одинаковый комментарий; вывод фиксируется в summary и артефакте.
- **Ограничения:** таймаут 20 минут, `concurrency` не запускает два аудита параллельно, права — `contents: read` и `issues: write`, без изменения кода и PR.

Ссылки на успешный ручной прогон и созданный учебный issue:

- Первый ручной прогон: https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/actions/runs/49246178373 — `decision: created`.
- Учебный issue: [#17 «У главной страницы нет meta description»](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues/17) — метки `needs-triage`, `audit-demo`.
- Повторный прогон с той же находкой: https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/actions/runs/49246387633 — `decision: duplicate`, новый issue не создан.
- Артефакты `audit-49246178373` и `audit-49246387633` содержат отчёт, контекст и вывод агента.

#### Личные выводы

- Больше всего удивила сама схема работы: агента можно подключить к репозиторию, выбрать модель и взаимодействовать с ним в открытых задачах обычными комментариями. Это заметно меняет привычный цикл разработки.
- Был заметный промах на фронте: агент сделал уникальный идентификатор встречи входным параметром, хотя система должна генерировать его сама при создании встречи. После этого я стал отдельно проверять, где заканчивается пользовательский сценарий и начинается ответственность системы.
- Главное правило после этого опыта: после каждого шага нужен тест «со стороны пользователя». Без него агент может не увидеть проблему в работе системы или платформы, даже если тесты и линтер зелёные.
- Агент экономит время на разработке, но добавляет его на ревью: текстов много, за ним нужно проверять. Одна небольшая доработка легко растягивается на несколько задач и длинное обсуждение.
- Большие правки и рефакторинг целой платформы я бы ему не доверил, особенно на слабой модели. Даже хороший промпт не даёт полного понимания платформы: инфраструктурные решения вроде настроек nginx, точек входа через балансировщик и прохождения звонкового трафика на стыках систем агенту не видны.
- Поэтому мой подход такой: агент — исполнитель на ограниченном участке, а постановка задачи, проверка пользовательских сценариев и решение о мерже остаются за человеком.

## Использование

Сервис работает для одного предустановленного Владельца календаря с часовым поясом `Europe/Moscow` и фиксированным расписанием: понедельник–пятница, 10:00–18:00. Регистрации и входа нет.

### Владелец календаря

1. На главной нажмите «Создать Тип мероприятия» или откройте `/events/new`.
2. Заполните название, необязательное описание и длительность от 15 до 240 минут, кратную 15. Идентификатор сервис генерирует сам в формате UUID.
3. После создания сервис покажет постоянную ссылку вида `/events/{uuid}`, кнопку копирования, а также действия «Создать ещё» и «Перейти к Бронированиям».
4. Общий список текущих и предстоящих Бронирований доступен по `/bookings` и через ссылку «Бронирования» в навигации. В нём видны название Типа мероприятия, дата и время начала и окончания по `Europe/Moscow`, имя, email и необязательный комментарий Гостя. Записи с прошедшим временем окончания в список не попадают.

Тип мероприятия неизменяем: после создания его нельзя отредактировать, скрыть или удалить.

### Гость

1. Откройте каталог `/events` или прямую ссылку `/events/{идентификатор}`.
2. Выберите дату в ближайших 14 календарных днях и свободный слот.
3. Введите имя, email и при желании комментарий, затем подтвердите Бронирование.
4. После успеха отображается подтверждение с датой, временем начала и окончания и часовым поясом.

Доступность общая для всех Типов мероприятий: занятое время исключается, а старт ровно в момент окончания другого Бронирования разрешён. Если слот заняли параллельно, сервис сообщит об этом и предложит выбрать другое время, сохранив введённые данные.

В MVP нет уведомлений на email, интеграций с внешними календарями, отмены и переноса Бронирований, нескольких Владельцев, авторизации, приватности, места проведения и списка участников.

## Исходный проект и решения

Приложение, Dockerfile, тесты, линтеры и воркфлоу перенесены из [ai-for-developers-project-386](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386).

- Спецификация MVP: [#9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/9)
- Тикеты реализации: [#10](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/10), [#11](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/11), [#12](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/12), [#13](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/13)
- Quality gates: [#14](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/14), [#15](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/15), [#16](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/16), [#17](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/17)
- Решения: [ADR-0001](docs/adr/0001-home-page-event-creation-flow.md) и [ADR-0002](docs/adr/0002-calendar-mvp-implementation.md) перенесены в этот репозиторий; оригиналы — в [docs/adr проекта 386](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/tree/main/docs/adr).
- Текущий трекер: [GitHub Issues этого репозитория](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues).

---

<details>
<summary>Автоматические тесты Хекслета</summary>

Тесты запускаются на каждый коммит. За запуск отвечает файл `.github/workflows/hexlet-check.yml` — не удаляйте и не переименовывайте ни его, ни репозиторий.

</details>

## О Хекслете

[Хекслет](https://ru.hexlet.io/) — школа программирования: авторские программы обучения с практикой, поддержкой наставников и реальными проектами, которые остаются в резюме. Этот репозиторий — один из таких проектов.
