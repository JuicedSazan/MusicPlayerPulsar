# План 1.3: визуализаторы

Цель: добавить новые визуализаторы, не удаляя существующие (кастомные `fx-*`,
Butterchurn, 3 текущих noisemaker). Версия 1.3, ветка `feature/visualizers-1.3`,
тесты на `pulsar-test` (Cloady), прод на Render остаётся 1.2.1 до приёмки.

## Что уже есть в проекте

| Слой | Где | Примечание |
|---|---|---|
| Кастомные Canvas-сцены | `app.js` (`vizModes`, `draw()`) | `fx-*`, работают всегда, без WebGL |
| Butterchurn | `engines.js` + `vendor/butterchurn` + `presets/butterchurn` (15 JSON) | MilkDrop в браузере, WebGL2 |
| Noisemaker | `engines.js` (`nmPrograms`, `SHADER_CDN = https://shaders.noisedeck.app/1`) | 3 сцены, аудио уже подключено через `audioState.updateFromAnalyser` |

Точки расширения (не ломать): `window.PulsarEngines.{select,update,prepare,stopIfInactive,getStatus}`,
`draw()` в `app.js` для `*-` движков, `vizModes` для списка.

## Этап 1. Noisemaker: 10 новых сцен (лучшие из каталога)

Каталог CDN содержит 228 эффектов: `synth/*` (mandelbrot, julia, mandala, sacredGeometry,
navierStokes, reactionDiffusion, cellularAutomata, spectrum, scope, polygon, ...),
`filter/*`, `mixer/*`, `points/*` (physarum, lenia, flock, buddhabrot, dla),
`synth3d/*`, `render/*`.

Добавляем 10 DSL-программ с аудио-реактивностью (`audio(band: audioBand.low|mid|high)`):
мандала, фрактал Мандельброта, священная геометрия, жидкость Навье-Стокса,
реакционно-диффузионная мандала, клеточный автомат, physarum-агенты, спектр,
торическая спираль, генеративная 3D-сцена. Каждая — `loadEffects([...])` + `compile(dsl)`.

## Этап 2. Библиотека сцен и выбор

- `viz/registry.js`: каталог `{id, name, category, engine, loader}` с ленивой загрузкой.
- Категории в `#vizOptions`: Кастомные · MilkDrop · Шейдеры · 3D · Ретро.
- Превью-миниатюра при наведении (запускается по клику, не всю сетку сразу).
- `localStorage` для избранного, `vizPrev/vizNext` листают только выбранную категорию.
- Старый UX (клавиши, фуллскрин, подсказка `#vizHint`) сохраняется.

## Этап 3. MilkDrop «на максималках»: projectM (WASM) + тысячи пресетов

- Бандл **projectM** (`libprojectM`) через Emscripten/WASM, рендер в WebGL2-канвас.
- Продакшн-вариант: [SilkDrop](https://silkdrop.vercel.app/) (готовый веб-порт, MIT-совместимый
  по исходникам) — берём как референс интеграции, либо свой бандл.
- Пресеты: [presets-cream-of-the-crop](https://github.com/projectM-visualizer/presets-cream-of-the-crop)
  и [presets-milkdrop-original](https://github.com/projectM-visualizer/presets-milkdrop-original) —
  топ-N (например 200 штук) кладём в `presets/projectm/` + manifest, остальное по требованию.
- Ленивая загрузка: WASM (~2–4 МБ) и пресеты тянутся **только** при первом выборе сцены.
- Fallback: если WASM не стартовал — остаётся Butterchurn, показываем причину в `#vizHint`.

## Этап 4. Shadertoy-адаптер

- `viz/shadertoy.js`: рендер-хост на WebGL2, подставляющий uniform-ы Shadertoy:
  `iTime`, `iResolution`, `iChannelTime`, а вместо `iChannel0` — текстура с
  `iSpectrum`/`iChannel1` волной, плюс готовые `iBass`, `iMid`, `iTreble`, `iPower`.
- Реестр сцен: `shadertoy/<slug>` → шейдер в `viz/shaders/*.glsl` + метаданные.
- Берём 10 лучших сцен из Shadertoy, совместимых по лицензии (CC BY-NC-SA и MIT),
  адаптируем заголовок (заменяем текстуры на наш анализатор).
- Шаблон нового шейдера в `viz/shaders/_template.glsl` + README: как добавить свою сцену.

## Критерии приёмки 1.3

1. Существующие 19 сцен (кастомные + 15 Butterchurn) и 3 noisemaker **не удалены** и работают.
2. +10 Noisemaker-сцен, +10 Shadertoy-сцен, +projectM MilkDrop с пресетами — переключение без перезагрузки.
3. В списке видны категории, избранное сохраняется, листание работает.
4. Аудио-реактивность во всех новых сценах (пауза → визуализатор замирает).
5. Загрузка: первая сцена Noisemaker — из кэша CDN; projectM и Shadertoy — лениво; страница не тяжелеет при старте.
6. Проверено на тестовом стенде `pulsar-test` (Cloady) + локальный headless-тест сцены.
