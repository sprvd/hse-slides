// Неофициальная адаптация шаблона НИУ ВШЭ. Все размеры даны в пунктах.
#import "charts.typ": swatches
#import "colors.typ": blue, navy
#let brand = (cover: 48pt, title: 24pt, body: 16pt, small: 11pt)
// Приближение градиента обложки по публичному превью Figma 43:597.
#let backdrop = gradient.linear(
  (rgb("#051e4f"), 0%),
  (rgb("#0a255a"), 10%),
  (rgb("#0d2962"), 20%),
  (rgb("#0f2c67"), 30%),
  (navy, 38%),
  (navy, 60%),
  (rgb("#0e316a"), 70%),
  (rgb("#0d3a6b"), 80%),
  (rgb("#0c416c"), 85%),
  (rgb("#0a496d"), 90%),
  (rgb("#08536f"), 95%),
  (rgb("#075e71"), 100%),
  angle: 57deg,
  space: rgb,
)
#let screen = (cover: 48pt, title: 32pt, body: 19pt, small: 13pt)
#let office = (cover: 43pt, title: 24pt, body: 13pt, small: 10pt)

#let _seal(dark, size) = image(
  if dark {
    "../static/images/seal-white.svg"
  } else {
    "../static/images/seal.svg"
  },
  width: size,
  alt: "Высшая школа экономики",
)
#let _mark(dark) = image(
  if dark {
    "../static/images/mark-white.svg"
  } else {
    "../static/images/mark.svg"
  },
  width: 35pt,
  alt: "ВШЭ",
)

// Измеряем содержимое до размещения, чтобы длинный текст не уехал в сноску.
#let _zone(x, y, w, h, name, body, valign: top, check: true) = context {
  let total = measure(body, width: w).height
  if check and total > h + 0.5pt {
    panic(
      "Слайд "
        + str(counter(page).get().first())
        + ", "
        + name
        + ": превышение высоты на "
        + str(calc.ceil((total - h) / 1pt))
        + " пт. Сократите текст или разделите слайд.",
    )
  }
  let offset = if valign == horizon {
    (h - total) / 2
  } else if valign == bottom {
    h - total
  } else {
    0pt
  }
  place(top + left, dx: x, dy: y + offset, block(
    width: w,
    breakable: false,
    body,
  ))
}

#let _title(body, size, color, weight: "regular", level: 2) = {
  show heading: it => block(width: 100%, above: 0pt, below: 0pt, {
    set par(leading: 0.34em)
    text(size: size, weight: weight, fill: color, it.body)
  })
  heading(level: level, numbering: none, body)
}

// Создаёт набор функций, замыкающих общие настройки одной презентации.
#let hse(
  title: [Название доклада],
  short: auto,
  unit: none,
  department: none,
  author: none,
  subtitle: none,
  date: none,
  font: "HSE Sans",
  sizes: brand,
  lang: "ru",
  numbers: true,
  total: false,
  check: true,
) = {
  let short-title = if short == auto { title } else { short }
  let zone = _zone.with(check: check)
  let sheet(dark, body, pattern: false, shade: false) = {
    set text(
      font: font,
      size: sizes.body,
      lang: lang,
      hyphenate: false,
      fill: if dark { white } else { navy },
    )
    set par(leading: 0.48em, spacing: 1em, justify: false)
    set block(above: 0pt, below: 0pt)
    set list(indent: 0pt, body-indent: 0.55em, spacing: 0.8em, marker: text(
      fill: if dark { white } else { blue },
    )[•])
    set enum(indent: 0pt, body-indent: 0.55em, spacing: 0.8em)
    show strong: it => text(
      weight: "semibold",
      fill: if dark { white } else { navy },
      it.body,
    )
    set raw(theme: none)
    show raw: set text(font: "DejaVu Sans Mono", size: 1.02em, fill: if dark {
      white
    } else {
      blue
    })
    show raw.where(block: true): set par(leading: 0.52em)
    page(
      width: 960pt,
      height: 540pt,
      margin: 0pt,
      numbering: none,
      fill: if dark and shade { backdrop } else if dark { navy } else { white },
      background: if pattern {
        image(
          if dark {
            "../static/images/dark.jpg"
          } else {
            "../static/images/light.jpg"
          },
          width: 100%,
          height: 100%,
          alt: "",
        )
      },
      body,
    )
  }
  let header(dark, label: auto, numbered: numbers) = {
    set text(size: sizes.small, fill: if dark { white } else { navy })
    set par(leading: 0.32em)
    zone(41pt, 37pt, 35pt, 36pt, "знак", _mark(dark))
    let label = if label == auto { short-title } else { label }
    zone(90pt, 37pt, 707pt, 35pt, "подпись в шапке", label, valign: horizon)
    if numbered {
      set text(size: if total { 15pt } else { 20pt })
      zone(
        810pt,
        37pt,
        104pt,
        35pt,
        "номер",
        align(right, context {
          counter(page).display(if total { "1 / 1" } else { "1" }, both: total)
        }),
        valign: horizon,
      )
    }
  }
  let classic(dark: true, pattern: true, size: 43pt, caption: auto) = sheet(
    dark,
    {
      let ink = if dark { white } else { navy }
      set text(fill: ink)
      set par(leading: 0.36em)
      zone(80pt, 76pt, 70pt, 71pt, "логотип", _seal(dark, 70pt))
      zone(
        167.5pt,
        76pt,
        if department == none { 620pt } else { 300pt },
        70pt,
        "подразделение",
        if unit != none { text(size: 16pt, unit) },
        valign: horizon,
      )
      if department != none {
        zone(
          493pt,
          76pt,
          315pt,
          70pt,
          "кафедра",
          text(size: 13pt, department),
          valign: horizon,
        )
      }
      zone(
        81pt,
        192pt,
        746pt,
        170pt,
        "заголовок обложки",
        _title(title, size, ink, weight: "regular", level: 1),
        valign: horizon,
      )
      zone(81pt, 383pt, 735pt, 82pt, "подзаголовок и автор", {
        let sub = if caption == auto { subtitle } else { caption }
        if sub != none {
          // В прежнем #title-slide автор мог отделяться от подзаголовка через #v(1fr).
          let bounded = caption != auto and author == none
          block(
            height: if bounded { 82pt } else { auto },
            text(size: 19pt, sub),
          )
        }
        if author != none {
          if sub != none { v(12pt) }
          text(size: 16pt, author)
        }
      })
      if date != none {
        zone(81pt, 487pt, 720pt, 24pt, "дата", text(size: 13pt, date))
      }
    },
    pattern: pattern,
  )

  // Знак и заголовок образуют единую группу с центром на y = 253.5 пт.
  let cover(
    dark: true,
    style: "classic",
    pattern: true,
    size: auto,
    caption: auto,
  ) = {
    assert(
      style in ("brand", "classic"),
      message: "Стиль обложки: brand или classic.",
    )
    if style == "classic" {
      classic(dark: dark, pattern: pattern, caption: caption, size: if size
        == auto {
        sizes.cover
      } else {
        size
      })
    } else {
      sheet(
        dark,
        {
          let ink = if dark { white } else { navy }
          let k = if size == auto {
            if sizes == screen { 32pt } else { 24pt }
          } else {
            size
          }
          zone(89.5pt, 186pt, 135pt, 136pt, "логотип", _seal(dark, 135pt))
          zone(
            265.5pt,
            145pt,
            626pt,
            219pt,
            "название и подзаголовок",
            {
              show heading: it => block({
                set text(size: k, weight: "regular", fill: ink)
                set par(leading: 0.41em)
                it.body
              })
              heading(level: 1, title)
              let sub = if caption == auto { subtitle } else { caption }
              if sub != none {
                v(15pt)
                text(size: 17pt, sub)
              }
            },
            valign: horizon,
          )
          let meta = (author, unit, department).filter(v => v != none)
          if meta.len() > 0 {
            zone(
              89.5pt,
              414pt,
              600pt,
              92pt,
              "сведения об авторе",
              text(size: 13pt, meta.join(linebreak())),
              valign: bottom,
            )
          }
          if date != none {
            zone(
              710pt,
              465pt,
              202pt,
              41pt,
              "дата",
              align(right, text(size: 12pt, date)),
              valign: bottom,
            )
          }
        },
        shade: true,
      )
    }
  }

  let slide(
    title,
    body,
    note: none,
    dark: false,
    label: auto,
    numbered: numbers,
    valign: top,
    size: sizes.title,
  ) = sheet(dark, {
    header(dark, label: label, numbered: numbered)
    let ink = if dark { white } else { navy }
    let head = _title(title, size, ink)
    context {
      let ht = measure(head, width: 868pt).height
      let start = calc.max(190pt, 119pt + ht + 22pt)
      let stop = if note == none { 496pt } else { 455pt }
      zone(46pt, 119pt, 868pt, 112pt, "заголовок", head)
      zone(
        46pt,
        start,
        868pt,
        stop - start,
        "основной блок",
        body,
        valign: valign,
      )
    }
    if note != none {
      zone(
        46pt,
        470pt,
        868pt,
        38pt,
        "примечание",
        text(size: sizes.small, fill: ink, note),
        valign: bottom,
      )
    }
  })

  let section(
    title,
    subtitle: none,
    number: none,
    dark: true,
    shade: true,
  ) = sheet(
    dark,
    {
      header(dark)
      let ink = if dark { white } else { navy }
      let x = if number == none { 46pt } else { 239pt }
      if number != none {
        zone(
          46pt,
          152pt,
          175pt,
          250pt,
          "номер раздела",
          text(size: 96pt, weight: "regular", fill: ink, number),
          valign: horizon,
        )
      }
      zone(
        x,
        152pt,
        905pt - x,
        250pt,
        "раздел",
        {
          _title(title, 36pt, ink, weight: "regular", level: 1)
          if subtitle != none {
            v(20pt)
            text(size: 18pt, fill: ink, subtitle)
          }
        },
        valign: horizon,
      )
    },
    shade: shade,
  )

  // Макет 10 презентации ВШЭ. До трёх крупных чисел в одном ряду.
  let figures(title, items, dark: false, size: 96pt, note: none) = sheet(dark, {
    assert(
      items.len() in (2, 3),
      message: "Укажите две или три пары (число, подпись).",
    )
    header(dark)
    let ink = if dark { white } else { navy }
    zone(46pt, 119pt, 868pt, 76pt, "заголовок", _title(title, sizes.title, ink))
    let step = if items.len() == 3 { 273.4pt } else { 446.8pt }
    for (i, item) in items.enumerate() {
      let x = 46pt + i * step
      let w = step - 33pt
      zone(
        x,
        208pt,
        w,
        96pt,
        "значение",
        text(size: size, item.first()),
        valign: horizon,
      )
      zone(x, 326pt, w, 118pt, "подпись показателя", item.last())
    }
    if note != none {
      zone(
        46pt,
        466pt,
        868pt,
        42pt,
        "примечание",
        text(size: sizes.small, note),
        valign: bottom,
      )
    }
  })

  // Макеты 8 и 9. Компактная подпись графика или заголовок.
  let exhibit(
    title,
    body,
    visual,
    note: none,
    dark: false,
    valign: horizon,
    compact: false,
  ) = sheet(dark, {
    header(dark)
    let ink = if dark { white } else { navy }
    let head = _title(title, if compact { 16pt } else { sizes.title }, ink)
    zone(46pt, 119pt, 340pt, 121pt, "заголовок иллюстрации", head)
    context {
      let y = calc.max(190pt, 119pt + measure(head, width: 340pt).height + 24pt)
      zone(
        46pt,
        y,
        340pt,
        (if note == none { 465pt } else { 397pt }) - y,
        "описание",
        body,
      )
    }
    if note != none {
      zone(46pt, 409pt, 327pt, 65pt, "примечание", text(
        size: sizes.small,
        note,
      ))
    }
    zone(415pt, 114pt, 502pt, 338pt, "иллюстрация", visual, valign: valign)
  })

  // Макеты 6 и 7. Текст слева и крупная фраза справа.
  let focus(title, body, message, dark: true, note: none) = sheet(dark, {
    header(dark)
    let ink = if dark { white } else { navy }
    zone(46pt, 119pt, 870pt, 63pt, "заголовок", _title(title, sizes.title, ink))
    zone(46pt, 190pt, 340pt, 203pt, "описание", body)
    zone(493pt, 190pt, 424pt, 274pt, "ключевая фраза", text(
      size: 32pt,
      message,
    ))
    if note != none {
      zone(46pt, 409pt, 327pt, 72pt, "примечание", text(
        size: sizes.small,
        note,
      ))
    }
  })

  // Макеты 3 и 4. В квадрат можно поместить фото, схему или любой блок Typst.
  let photo(title, body, visual, dark: false, fit: "cover", alt: none) = sheet(
    dark,
    {
      header(dark)
      let ink = if dark { white } else { navy }
      let head = _title(title, sizes.title, ink)
      zone(46pt, 119pt, 413pt, 118pt, "заголовок", head)
      context {
        let start = calc.max(
          190pt,
          119pt + measure(head, width: 413pt).height + 22pt,
        )
        zone(46pt, start, 413pt, 456pt - start, "текст рядом с фото", body)
      }
      let pic = if type(visual) in (str, path) {
        image(visual, width: 340pt, height: 340pt, fit: fit, alt: alt)
      } else {
        visual
      }
      zone(526pt, 114pt, 340pt, 341pt, "фото", pic, valign: horizon)
    },
  )

  let three(title, first, second, third, dark: false, note: none) = slide(
    title,
    grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 20pt,
      first, second, third,
    ),
    dark: dark,
    note: note,
  )

  // Макеты 11 и 12. Ширину таблицы определяет наличие бокового текста.
  let tabular(title, body, aside: none, note: none) = sheet(false, {
    header(false)
    let w = if aside == none { 870pt } else { 600pt }
    let cap = _title(title, 16pt, navy)
    zone(46pt, 117pt, w, 52pt, "название таблицы", cap)
    context {
      let y = calc.max(
        if aside == none { 156pt } else { 174pt },
        117pt + measure(cap, width: w).height + 17pt,
      )
      zone(
        46pt,
        y,
        w,
        (if note == none { 498pt } else { 440pt }) - y,
        "таблица",
        body,
      )
      if aside != none {
        zone(684pt, y, 231pt, 440pt - y, "комментарий к таблице", aside)
      }
    }
    if note != none {
      zone(46pt, 455pt, w, 55pt, "примечание", text(size: sizes.small, note))
    }
  })

  let palette(title, body) = sheet(false, {
    header(false)
    let head = _title(title, sizes.title, navy)
    zone(46pt, 119pt, 340pt, 106pt, "заголовок", head)
    context {
      let y = calc.max(190pt, 119pt + measure(head, width: 340pt).height + 22pt)
      zone(46pt, y, 340pt, 482pt - y, "описание палитры", body)
    }
    zone(424.6pt, 114pt, 492pt, 368pt, "палитра", grid(
      columns: (65.4pt,) * 5, column-gutter: 40.9pt, row-gutter: 34.3pt,
      ..swatches.map(c => circle(radius: 32.7pt, fill: c))
    ))
  })

  // Свободное поле с шапкой. Без заголовка поле занимает всю высоту под шапкой.
  let canvas(
    body,
    title: none,
    dark: false,
    numbered: numbers,
    label: auto,
    note: none,
    valign: top,
    size: sizes.title,
  ) = {
    if title != none {
      slide(
        title,
        body,
        dark: dark,
        numbered: numbered,
        label: label,
        note: note,
        valign: valign,
        size: size,
      )
    } else {
      sheet(dark, {
        header(dark, numbered: numbered, label: label)
        zone(
          46pt,
          114pt,
          868pt,
          if note == none { 382pt } else { 341pt },
          "свободное поле",
          body,
          valign: valign,
        )
        if note != none {
          zone(
            46pt,
            470pt,
            868pt,
            38pt,
            "примечание",
            text(size: sizes.small, note),
            valign: bottom,
          )
        }
      })
    }
  }

  let closing(dark: true, body: none, shade: false) = sheet(
    dark,
    {
      let y = if body == none { 199pt } else { 123pt }
      zone(409pt, y, 142pt, 143pt, "логотип", _seal(dark, 142pt))
      if body != none {
        zone(70pt, 310pt, 820pt, 165pt, "контакты", align(center, text(
          size: 22pt,
          fill: if dark { white } else { navy },
          body,
        )))
      }
    },
    shade: shade,
  )
  (
    cover: cover,
    slide: slide,
    section: section,
    closing: closing,
    exhibit: exhibit,
    focus: focus,
    figures: figures,
    photo: photo,
    three: three,
    tabular: tabular,
    palette: palette,
    canvas: canvas,
  )
}
