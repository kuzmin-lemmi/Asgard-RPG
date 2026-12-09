# Наследие Асгарда — RPG на Lua

Эталонный код и план курса **«Наследие Асгарда: Создай игру и изучи Lua. Часть 2»** на Stepik (`course/287360`).

## Содержимое репозитория

- [`main.lua`](main.lua) — актуальная эталонная версия игры (финал Модуля 3: архитектура «Данные → Функции → `RunGame()`»).
- [`COURSE_PLAN_PART2.md`](COURSE_PLAN_PART2.md) — подробный план Части 2 (6 модулей, 24 урока).
- [`checkpoints/`](checkpoints/) — эталонные контрольные точки проекта по вехам курса:
  - [`part1_final_main.lua`](checkpoints/part1_final_main.lua) — стартовый эталон после Части 1 (урок `1.3`);
  - [`module2_final_main.lua`](checkpoints/module2_final_main.lua) — финал Модуля 2: Внешний Периметр (урок `2.5`);
  - [`module3_final_main.lua`](checkpoints/module3_final_main.lua) — финал Модуля 3: Инженерный подход и `RunGame()` (урок `3.4`).

## Запуск

```bash
lua main.lua
```

> На macOS и Linux при необходимости удалите первую строку `os.execute("chcp 65001")` — она нужна только для кодировки UTF-8 в консоли Windows.
