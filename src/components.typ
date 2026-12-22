#import "colors.typ": blue, gray, navy, rule

#let split(a, b, widths: (1fr, 1fr), gap: 48pt, valign: top) = grid(
  columns: widths, column-gutter: gap, align: left + valign, a, b,
)

#let metric(value, caption, size: 82pt, color: auto) = context {
  let color = if color == auto {
    if text.fill == white { white } else { navy }
  } else {
    color
  }
  set par(leading: 0.38em)
  block(text(size: size, fill: color, weight: "regular", value))
  v(15pt)
  text(size: 16pt, fill: color, caption)
}

// Строки данных нумеруются с единицы. В первой колонке ожидаются подписи.
#let data-table(
  headers,
  rows,
  highlight: none,
  widths: auto,
  size: 15pt,
  padding: 15pt,
) = {
  let n = headers.len()
  assert(
    n > 0 and rows.all(r => r.len() == n),
    message: "Проверьте число ячеек в строках.",
  )
  set text(size: size, fill: navy)
  table(
    columns: if widths == auto { (1fr,) * n } else { widths },
    align: (x, y) => (if x == 0 { left } else { right }) + horizon,
    inset: (x: 12pt, y: padding),
    fill: (_, y) => if y == 0 {
      rgb("#F2F2F2")
    } else if y == highlight {
      rgb("#CDDDF0")
    } else {
      white
    },
    stroke: (_, y) => (top: 0.75pt + rule, bottom: 0.75pt + rule),
    table.header(..headers.map(h => text(fill: navy, weight: "regular", h))),
    ..rows
      .enumerate()
      .map(((i, row)) => row.map(c => if i + 1 == highlight {
        text(weight: "semibold", fill: navy, c)
      } else {
        c
      }))
      .flatten(),
  )
}

// Каждая пара содержит подпись и неотрицательное число.
#let bars(
  items,
  limit: auto,
  highlight: none,
  suffix: "",
  thickness: 26pt,
  gap: 19pt,
) = context {
  let ink = if text.fill == white { white } else { navy }
  assert(
    items.len() > 0 and items.all(i => i.at(1) >= 0),
    message: "Для диаграммы нужны неотрицательные значения.",
  )
  let peak = calc.max(..items.map(i => i.at(1)))
  let scale = if limit == auto { calc.max(1, peak) } else { limit }
  assert(scale >= peak and scale > 0, message: "Проверьте максимум шкалы.")
  grid(
    columns: (auto, 1fr, auto), column-gutter: 16pt, row-gutter: gap,
    align: (left + horizon, left + horizon, right + horizon),
    ..items
      .enumerate()
      .map(((j, item)) => {
        let (name, value) = item
        let accent = j + 1 == highlight
        let color = if accent or highlight == none {
          ink
        } else if ink == white {
          gray
        } else {
          rgb("#7DA0D3")
        }
        let label = str(value).replace(".", ",") + suffix
        (
          name,
          rect(width: value / scale * 100%, height: thickness, fill: color),
          text(
            weight: if accent { "bold" } else { "regular" },
            fill: ink,
            label,
          ),
        )
      })
      .flatten(),
  )
}

#let callout(body, color: auto) = context {
  let ink = if color == auto { text.fill } else { color }
  block(
    width: 100%,
    stroke: (left: 3pt + ink),
    inset: (left: 16pt, y: 6pt),
    body,
  )
}

#let card(title, body) = block(width: 100%, fill: rgb("#EEF3FB"), inset: 18pt, {
  set text(fill: navy)
  text(weight: "semibold", title)
  v(12pt)
  body
})
