# hse-slides

Шаблон для оформления презентаций в формате НИУ ВШЭ для Typst.

## Установка одной командой

Для macOS и Linux понадобятся [Typst CLI](https://github.com/typst/typst/releases) версии 0.15.1 или новее, Bash, curl и tar. Git, Python и права администратора не нужны. Команда запускает [install.sh](install.sh) из ветки `main`.

```bash
curl -fsSL https://raw.githubusercontent.com/sprvd/hse-slides/main/install.sh | bash
```

Создайте презентацию в любой рабочей папке.

```bash
typst init @local/hse-slides:1.0.0 my-talk
typst compile my-talk/main.typ
```

Откройте `my-talk/main.typ` и замените данные в `presentation.with`. Для пересборки при сохранении запустите `typst watch my-talk/main.typ`.

## Навык для ИИ-агентов

[Навык hse-slides](skills/hse-slides/SKILL.md) помогает агенту составить доклад, выбрать макеты, сверить оформление с рекомендациями ВШЭ и проверить готовые слайды. Установите его для Codex и OpenCode через [skills CLI](https://github.com/vercel-labs/skills). Для команды нужен Node.js с npx.

```bash
npx skills add sprvd/hse-slides --skill hse-slides -g -a codex opencode
```

Для установки только в текущий проект уберите `-g`. Для выбора других агентов уберите `-a codex opencode`. Навык и пакет Typst устанавливаются отдельно. Если вам нужен только разбор PDF, Typst не требуется. Для сборки презентации установите пакет по инструкции выше.

## Обновление пакета Typst

```bash
hse-slides update
```

Если команда недоступна, выполните `~/.local/bin/hse-slides update` или повторите установку. Для короткой команды добавьте `export PATH="$HOME/.local/bin:$PATH"` в профиль оболочки.

Скрипт загружает архив `main` во временную папку и проверяет сборку стартового проекта. Если содержимое установленной версии изменилось, скрипт сохраняет старую копию рядом и выводит путь к ней. Версии с другим номером, ручные установки и символьные ссылки на рабочие копии остаются без изменений. При смене версии поправьте номер в импорте тех презентаций, которые хотите перевести на новую версию.

## Что устанавливается

- Пакет `@local/hse-slides` в каталог из `typst info`. Можно задать `TYPST_PACKAGE_PATH`.
- Ссылка `~/.local/bin/hse-slides` для обновлений.
- Если Typst не видит HSE Sans, установщик копирует отсутствующие файлы шрифта в `~/Library/Fonts` на macOS или `${XDG_DATA_HOME:-$HOME/.local/share}/fonts/hse-slides` на Linux. Если шрифт всё ещё не виден, установщик напечатает команду с `--font-path`.

![Титул, фотография, колонки, таблица и диаграммы](assets/thumbnail.png)

## Минимальная презентация

```typst
#import "@local/hse-slides:1.0.0": *

#show: presentation.with(
  title: "Attention Is All You Need",
  author: "Daniel",
  unit: [Факультет компьютерных наук],
  lang: "en",
)

#cover()

#slide[
  = Introduction

  Hello, world!
]

#closing()
```

Можно также писать `#slide[Introduction][Hello, world!]`. Слайд без заголовка занимает всё поле под шапкой. Вызов `#cover()` ставит тёмный титул с орнаментом в нужное место. Для автоматической обложки задайте `auto-cover: true` и уберите явный вызов.

## Примеры и справочник

| Файл | Назначение |
| --- | --- |
| [template/main.typ](template/main.typ) | Стартовый проект на шесть слайдов для `typst init` |
| [examples/catalog.typ](examples/catalog.typ) | 21 слайд с комментариями по номерам страниц. Примеры всех 17 макетов |
| [examples/demo.typ](examples/demo.typ) | Доклад по машинному обучению с формулами, данными и кодом |
| [docs/layouts.md](docs/layouts.md) | Параметры, размеры, диаграммы и соответствие PowerPoint |
| [lib.typ](lib.typ) | Экспортируемые функции и цвета |
