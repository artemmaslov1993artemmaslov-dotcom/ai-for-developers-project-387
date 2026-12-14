# Changelog

## [0.6.0](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/compare/call-calendar-v0.5.0...call-calendar-v0.6.0) (2026-12-14)


### Features

* **audit:** добавить аудит по расписанию ([c92846e](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/c92846ea3da99926af7d99ceb898ef6bf103117f))


### Bug Fixes

* **agent:** исправить классификацию и публикацию при сбое checkout ([203c47c](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/203c47c1d470da3cda72638689c34f73e5281d12))
* **agent:** уточнить SHA и повтор публикации лимита ([0ef0e3d](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/0ef0e3d9b232121b90ea5792485b5f05068875bd))
* **agent:** учитывать повторы бюджета и публиковать причины отказа ([47df071](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/47df07173ef609224d046bd5d5c5148540acf434))
* **agent:** учитывать повторы бюджета и публиковать причины отказа ([d095c3d](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/d095c3d9f0957c05c777f6ef9111a38ffe23765b))
* **audit:** писать тело issue в UTF-8 ([e0bad1f](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/e0bad1f75da81c73310a04612564bc73362077af))

## [0.5.0](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/compare/call-calendar-v0.4.0...call-calendar-v0.5.0) (2026-12-13)


### Features

* **calendar:** тема разговора в бронировании ([#8](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues/8), [#9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues/9), [#10](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues/10), [#11](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/issues/11)) ([d685ce6](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/d685ce6cc3dadc2356e7ae6498c280814b4b0897))


### Bug Fixes

* **agent:** разрешить отчёт о лимите в PR ([227598b](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/227598b9c94dacb777691b210dcc4b6fefba88a9))

## [0.4.0](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/compare/call-calendar-v0.3.0...call-calendar-v0.4.0) (2026-12-13)


### Features

* **agent:** добавить авторевью PR и лимит запусков ([c2de891](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/c2de8917f0f936ccdde85178f080b630bc2e663b))
* **agent:** добавить автотриаж новых обращений ([7fcc4c2](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/7fcc4c240a2b893b0ad1a095786b5dcc3e16195e))


### Bug Fixes

* **agent:** не менять ветку в implement-spec на раннере ([a500a4b](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/a500a4b41e77e2a512e65e9b980e2cd661aa36e8))

## [0.3.0](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/compare/call-calendar-v0.2.0...call-calendar-v0.3.0) (2026-12-13)


### Features

* **agent:** подключить OpenCode к GitHub Actions ([c311d93](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-387/commit/c311d930d85cd710b07710ffb7f1031ba75c4369))

## [0.2.0](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/compare/call-calendar-v0.1.0...call-calendar-v0.2.0) (2026-12-12)


### Features

* **api:** expose upcoming bookings endpoint ([418bcf9](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/418bcf98938bff0f6958b1063c199544a41cdf29))
* **calendar:** add availability endpoint with weekly schedule ([9504f52](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/9504f52982cd763594dba8564fac4c65a7d67648))
* **calendar:** add event type creation and catalog ([5a49315](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/5a4931594911ec27cdcc91ede9c2660c12ba6e2a))
* **calendar:** add guest slot selection page ([293180a](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/293180a7212b499465ca781b81f2f3f54915f702))
* **calendar:** create bookings with database overlap protection ([110e5fb](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/110e5fb6c9a2af98cdcfbb4433c60b2c329029ab))
* **server:** serve upcoming bookings list ([2b748b7](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/2b748b750b80b496af05705f962c7017b22afdcd))
* **web:** add guest booking form with conflict recovery ([d36e5ec](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/d36e5ecbc031f56155e61ea8a3079eca42f77139))
* **web:** add home page navigation and tests ([e1dde57](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/e1dde571eb378875beb39bb69bd47f6bf5cd20e5))
* **web:** add owner bookings page and navigation ([a1ff971](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/a1ff97160e9a8ccfb830e8576cc6a12b72654cd0))


### Bug Fixes

* **calendar:** map malformed JSON to validation error ([a8f4b79](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/a8f4b79f33e59af3a714659d60b628120e25d1c9))
* **server:** return validation error for unsupported content type ([c2ac16b](https://github.com/artemmaslov1993artemmaslov-dotcom/ai-for-developers-project-386/commit/c2ac16b7ff1933c992b8287def23872a8dc045a9))
