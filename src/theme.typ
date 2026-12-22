#import "layouts.typ": brand, hse

#let presentation(
  title: auto,
  author: none,
  subtitle: none,
  short: auto,
  date: none,
  unit: auto,
  department: none,
  work-title: auto,
  organization: none,
  sizes: brand,
  font: "HSE Sans",
  lang: "ru",
  numbers: true,
  total: false,
  check: true,
  auto-cover: false,
  body,
) = {
  let name = if title != auto {
    title
  } else if work-title != auto {
    work-title
  } else {
    [Название презентации]
  }
  let layouts = hse(
    title: name,
    short: short,
    author: author,
    subtitle: subtitle,
    date: date,
    unit: if unit == auto { organization } else { unit },
    department: department,
    sizes: sizes,
    font: font,
    lang: lang,
    numbers: numbers,
    total: total,
    check: check,
  )
  show <hse-slides-v1-page>: it => {
    let (kind, args) = it.value
    let render = layouts.at(kind)
    render(..args)
  }
  if auto-cover { (layouts.cover)() }
  body
}
