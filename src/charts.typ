// Палитра из образца 13, слева направо по строкам.
#let swatches = (
  "0E2D69",
  "234A9B",
  "11A0D7",
  "029C63",
  "EB681F",
  "7D4EBA",
  "E61F3D",
  "FBBA00",
  "7DA0D3",
  "47A0A0",
  "EB8C3C",
  "96628C",
  "CD5A5A",
  "FFD746",
  "CDDDF0",
  "D7EBB4",
  "FFDC91",
  "D7C3F1",
  "F6C3C3",
  "FFF07D",
).map(c => rgb(c))
#let _ink = swatches.first()
#let _bar-colors = (
  rgb("BFBFBF"),
  rgb("1656A6"),
  _ink,
  swatches.at(2),
  swatches.at(9),
)
#let _ring-colors = (0, 1, 6, 2, 13, 3, 4, 11).map(i => swatches.at(i))
#let _line-colors = (12, 13, 6, 2, 5, 3, 0).map(i => swatches.at(i))
#let _fmt(n) = str(calc.round(n, digits: 2)).replace(".", ",")
#let _key(names, colors) = align(center, {
  set text(size: 12pt)
  for (j, name) in names.enumerate() {
    if j > 0 { h(14pt, weak: true) }
    box[#box(width: 9pt, height: 9pt, fill: colors.at(j))#h(5pt)#name]
  }
})
#let _check(labels, series, colors) = {
  assert(
    labels.len() > 0 and series.len() > 0 and series.len() <= colors.len(),
    message: "Проверьте число категорий, рядов и цветов.",
  )
  assert(
    series.all(s => (
      s.last().len() == labels.len() and s.last().all(v => v >= 0)
    )),
    message: "Каждой категории нужно одно неотрицательное число в каждом ряду.",
  )
}

// Ряды имеют вид (([Название], (значения...)), ...).
#let grouped-bars(
  labels,
  series,
  limit: auto,
  colors: _bar-colors,
  thickness: 10pt,
  gap: 16pt,
  suffix: "",
) = {
  _check(labels, series, colors)
  let peak = calc.max(..series.map(s => calc.max(..s.last())))
  let scale = if limit == auto { calc.max(1, peak) } else { limit }
  assert(
    scale >= peak and scale > 0,
    message: "Максимум шкалы меньше значения.",
  )
  set text(size: 13pt)
  grid(
    columns: (auto, 1fr), column-gutter: 14pt, row-gutter: gap,
    align: (right + horizon, left + horizon),
    ..labels
      .enumerate()
      .map(((i, label)) => (
        label,
        grid(
          columns: (1fr, auto), column-gutter: 9pt, row-gutter: 3pt,
          align: (left + horizon, right + horizon),
          ..series
            .enumerate()
            .map(((j, s)) => {
              let n = s.last().at(i)
              (
                rect(
                  width: 100% * n / scale,
                  height: thickness,
                  fill: colors.at(j),
                ),
                text(size: 12pt, _fmt(n) + suffix),
              )
            })
            .flatten()
        ),
      ))
      .flatten()
  )
  v(19pt)
  _key(series.map(s => s.first()), colors)
}

// Линии на общей шкале с нулевой базой. Для накопления суммируем ряды снизу вверх.
#let trend(
  labels,
  series,
  stacked: true,
  colors: _line-colors,
  limit: auto,
  height: 205pt,
  ticks: 4,
) = layout(area => {
  _check(labels, series, colors)
  let n = labels.len()
  assert(
    n >= 2 and ticks > 0,
    message: "Нужны минимум две точки и одно деление.",
  )
  let data = series.map(s => s.last())
  if stacked {
    for j in range(1, data.len()) {
      data.at(j) = range(n).map(i => data.at(j).at(i) + data.at(j - 1).at(i))
    }
  }
  let peak = calc.max(..data.flatten())
  let scale = if limit == auto {
    ticks * calc.max(1, calc.ceil(peak / ticks))
  } else {
    limit
  }
  assert(
    scale >= peak and scale > 0,
    message: "Максимум шкалы меньше значения.",
  )
  let width = area.width - 80pt
  let x(i) = 46pt + i * width / (n - 1)
  let y(value) = 10pt + height * (1 - value / scale)
  set text(size: 13pt)
  block(width: 100%, height: height + 49pt, {
    for i in range(ticks + 1) {
      let val = scale * i / ticks
      place(top + left, dy: y(val), dx: x(0), line(
        length: width,
        stroke: 0.6pt + rgb("C6C6C6"),
      ))
      place(top + left, dy: y(val) - 5pt, box(width: 37pt, align(
        right,
        _fmt(val),
      )))
    }
    for (i, label) in labels.enumerate() {
      place(top + left, dx: x(i) - 33pt, dy: y(0) + 13pt, box(
        width: 66pt,
        align(center, label),
      ))
    }
    for (j, row) in data.enumerate() {
      let color = colors.at(j)
      for i in range(1, n) {
        place(top + left, line(
          start: (x(i - 1), y(row.at(i - 1))),
          end: (x(i), y(row.at(i))),
          stroke: 2.4pt + color,
        ))
      }
      for (i, value) in row.enumerate() {
        place(top + left, dx: x(i) - 4pt, dy: y(value) - 4pt, circle(
          radius: 4pt,
          fill: color,
        ))
      }
    }
  })
  _key(series.map(s => s.first()), colors)
})

// Круг и кольца рисуются из числовых данных. Все подписи остаются текстом.
#let parts(
  items,
  kind: "pie",
  colors: auto,
  diameter: 250pt,
  hole: auto,
  digits: 0,
  caption: none,
) = {
  assert(
    kind in ("pie", "ring", "pattern"),
    message: "Варианты: pie, ring, pattern.",
  )
  assert(
    items.len() > 0 and items.all(p => p.last() >= 0),
    message: "Проверьте значения долей.",
  )
  let sum = items.map(s => s.last()).sum()
  assert(sum > 0, message: "Сумма должна быть больше нуля.")
  let patterned = kind == "pattern"
  let cut = if hole != auto {
    hole
  } else if kind == "pie" {
    0%
  } else if patterned {
    42%
  } else {
    47%
  }
  assert(
    cut >= 0% and cut < 100%,
    message: "Диаметр отверстия должен быть от 0% до 100% исключительно.",
  )
  let scheme = if colors != auto {
    colors
  } else if kind == "pie" and items.len() <= 4 {
    (_ink, rgb("BFBFBF"), rgb("D9D9D9"), rgb("1656A6"))
  } else {
    _ring-colors
  }
  assert(
    items.len() <= scheme.len() or patterned,
    message: "Добавьте цвета для всех секторов.",
  )
  let texture = tiling(size: (4pt, 4pt), {
    place(top + left, square(size: 4pt, fill: _ink))
    place(top + left, square(size: 1.5pt, fill: rgb("305DAA")))
    place(top + left, dx: 2pt, dy: 2pt, square(
      size: 1.5pt,
      fill: rgb("305DAA"),
    ))
  })
  let radius = diameter / 2
  let point(a, r) = (radius + r * calc.sin(a), radius - r * calc.cos(a))
  let sectors = block(width: diameter, height: diameter, {
    let a = 0deg
    for (i, item) in items.enumerate() {
      let sweep = 360deg * item.last() / sum
      if sweep == 0deg { continue }
      let steps = calc.max(2, calc.ceil(sweep / 1deg))
      let angles = range(steps + 1).map(j => a + sweep * j / steps)
      let outer = angles.map(t => point(t, radius))
      let inner = if cut == 0% {
        ((radius, radius),)
      } else {
        angles.rev().map(t => point(t, radius * cut))
      }
      let fill = if patterned { texture } else { scheme.at(i) }
      place(top + left, polygon(
        ..outer,
        ..inner,
        fill: fill,
        stroke: 1pt + white,
      ))
      let middle = a + sweep / 2
      let distance = (
        radius * (if cut == 0% { 0.66 } else { (1 + cut / 100%) / 2 })
      )
      if sweep > 16deg and (patterned or kind == "pie") {
        let light = not patterned and luma(fill).components().first() > 55%
        let label = if patterned {
          str(i + 1)
        } else {
          (
            str(calc.round(item.last() / sum * 100, digits: digits)).replace(
              ".",
              ",",
            )
              + "%"
          )
        }
        place(
          center + horizon,
          dx: distance * calc.sin(middle),
          dy: -distance * calc.cos(middle),
          text(
            size: 13pt,
            weight: "semibold",
            fill: if light { _ink } else { white },
            label,
          ),
        )
      }
      a += sweep
    }
    if cut > 0% and caption != none {
      place(center + horizon, text(size: 20pt, caption))
    }
  })
  set text(size: 14pt)
  grid(
    columns: (diameter, 1fr),
    column-gutter: 25pt,
    align: left + horizon,
    sectors,
    grid(
      columns: (auto, 1fr, auto), column-gutter: 9pt, row-gutter: 13pt,
      align: (right + horizon, left + horizon, right + horizon),
      ..items
        .enumerate()
        .map(((i, pair)) => (
          if patterned {
            text(weight: "semibold", str(i + 1))
          } else {
            square(size: 11pt, fill: scheme.at(i))
          },
          pair.first(),
          str(calc.round(pair.last() / sum * 100, digits: digits)).replace(
            ".",
            ",",
          )
            + "%",
        ))
        .flatten()
    ),
  )
}
