# Реализация спецификации

Спецификация MVP [#9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/9) реализована скиллом `/implement-spec`: интеграционная ветка, отдельные ветки под тикеты, code review и правки после ревью.

Ссылки в этом файле ведут в исходный репозиторий первого проекта, где создавались задачи и ветки. Текущий трекер — [GitHub Issues репозитория 387](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues).

## MVP календаря

- Спецификация: [#9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/9).
- Тикеты: [#10](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/10), [#11](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/11), [#12](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/12), [#13](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/13).
- Интеграционная ветка: `feat/mvp-calendar`; ветки тикетов — `feat/mvp-calendar-10` … `feat/mvp-calendar-13`.
- Правки после code review: `fix/mvp-calendar-review`.
- Merge в `main`: `6a5676a` (`chore(calendar): merge code review fixes`).
- После merge тикеты закрыты, общая проверка — `mise run check`.

## Quality gates

- Тикеты: [#14](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/14), [#15](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/15), [#16](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/16), [#17](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/17).
- Интеграционная ветка: `feat/quality-gates`.
- Правки после code review: `fix/quality-review`.
- Merge в `main`: `50b1cab` (`chore(quality): merge review fixes (#14)`).

## Где смотреть следы

- `git log --graph --oneline --decorate --all` — интеграционные ветки, ветки тикетов и merge-коммиты.
- GitHub Issues [#9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/9)–[#17](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/issues/17) в исходном репозитории — спецификация, тикеты, зависимости и результаты проверок.
- Решения: [ADR-0001](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/blob/main/docs/adr/0001-home-page-event-creation-flow.md) и [ADR-0002](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/blob/main/docs/adr/0002-calendar-mvp-implementation.md) в исходном репозитории; их копии лежат в `docs/adr/` этого репозитория.
- Ветки опубликованы в `origin` исходного репозитория. Локальные `.agents/` и `skills-lock.json` не коммитятся по правилам репозитория.

Исторические ветки созданы до шага Docker, поэтому их запуски `hexlet-check` падают на отсутствии `Dockerfile`. Это ожидаемо: актуальная автопроверка и зелёный прогон — на `main`.

У скилла нет отдельного файла-отчёта: его результат — интеграционная ветка, правки после ревью и закрытые тикеты.
