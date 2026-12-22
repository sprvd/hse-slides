# hse-slides

Неофициальная тема НИУ ВШЭ для Typst. Формат 16∶9, 17 макетов из шаблона PowerPoint, редактируемые диаграммы и проверка высоты текста. Внешних пакетов Typst нет.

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

## Обновление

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

Исходники можно скачать [одним архивом](https://github.com/sprvd/hse-slides/archive/refs/heads/main.zip). Примеры ниже собираются из корня распакованного архива после установки пакета.

| Файл | Назначение |
| --- | --- |
| [template/main.typ](template/main.typ) | Стартовый проект на шесть слайдов для `typst init` |
| [examples/catalog.typ](examples/catalog.typ) | 21 слайд с комментариями по номерам страниц. Примеры всех 17 макетов |
| [examples/demo.typ](examples/demo.typ) | Доклад по машинному обучению с формулами, данными и кодом |
| [docs/layouts.md](docs/layouts.md) | Параметры, размеры, диаграммы и соответствие PowerPoint |
| [lib.typ](lib.typ) | Экспортируемые функции и цвета |

```sh
typst compile --font-path static/fonts examples/catalog.typ
typst compile --font-path static/fonts examples/demo.typ
```

Для своей фотографии передайте `path("photo.jpg")` из файла презентации. Если копируете слайды 3 и 4 каталога, поместите `sample.jpg` рядом с вашей презентацией или замените путь.

## Установка из исходников и Windows

Для разработки или Windows можно использовать [локальный установщик](scripts/install.py). Нужен Python 3.11+. Запустите из корня репозитория `python3 scripts/install.py --link` или `py scripts/install.py` в Windows. Этот способ требует отдельного подключения шрифтов.

- **Разработка.** С `--link` Typst читает рабочую папку. Изменения в исходниках видны при следующей сборке. Не перемещайте эту папку после установки. Если Windows запрещает создание символьной ссылки, используйте обычную установку.
- **Фиксированная версия.** Запустите `python3 scripts/install.py` из нужного снимка кода. Существующая версия не перезаписывается. Для нового релиза установите копию с другим номером. Ссылка на изменяемую ветку не фиксирует старый релиз.
- **Расположение.** Установщик учитывает `--package-path`, затем `TYPST_PACKAGE_PATH`, затем запрашивает путь через `typst info --format json`. Пример отдельной установки — `python3 scripts/install.py --package-path ./build/packages`. При такой установке передавайте тот же `--package-path ./build/packages` в `typst init` и `typst compile`.
- **Шрифты.** В `static/fonts/HSE_Sans` лежат шесть OTF из исходного проекта. Чтобы собирать презентации из любой папки без дополнительных флагов, установите их в систему или добавьте абсолютный путь к `static/fonts` в `TYPST_FONT_PATHS`. Установщик не меняет системные настройки.
- **Версия пакета.** Используется локальное пространство имён `@local`. Публикация в Typst Universe для этого не требуется. См. [локальные пакеты](https://github.com/typst/packages#local-packages) и [пути к ресурсам](https://typst.app/docs/reference/foundations/path/).

## Переход с предыдущих версий

Из `0.1.0` сохранены `work-title`, `organization`, `department`, `#title-slide[...]`, `#slide[...]`, `#final-slide[]` и прежние имена цветов. Замените первую строку на импорт выше. `title` имеет приоритет над `work-title`, а `unit` над `organization`. Оформление изменилось. Функции оверлеев Polylux и их специальные параметры не входят в пакет.

В проектах на базе `hse.typ` из v3 замените импорт на `#import "@local/hse-slides:1.0.0": *`. Фабрика `hse(...)` сохранена. Можно оставить прежнюю деструктуризацию или заменить её на `#show: presentation.with(...)`. Для файлов проекта в `photo` оберните путь в `path(...)`.

## Разработка

```sh
bash tests/install.sh
python3 tests/check.py
typstyle --check .
```

Проверки запускаются в отдельной временной папке. Они устанавливают пакет, создают проект, собирают PDF и SVG, сверяют число и размер страниц и проверяют обнаружение переполнения. Форматирование проверяется с Typstyle 0.15.4. Для новой версии обновите `typst.toml`, импорты в `template/`, `examples/` и `tests/`, а также документацию, затем запустите проверки и создайте тег релиза.

## Происхождение

Исходный проект [sprvd/hse-slides](https://github.com/sprvd/hse-slides) версии 0.1.0. Авторы в манифесте — @pine-free и @sprvd. Код распространяется по [MIT](LICENSE). Условия использования шрифтов, логотипов, фонов и фотографии определяют их правообладатели. [Источники оформления](docs/layouts.md#дизайн-и-источники).
