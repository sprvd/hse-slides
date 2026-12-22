// Передаём параметры слайда в правило show. Сами страницы создаёт тема.
// Метка ограничивает правило нашими элементами и не меняет чужие metadata.
#let _page(kind, ..args) = [
  #metadata((kind: kind, args: args)) <hse-slides-v1-page>
]

#let cover = _page.with("cover")
#let section = _page.with("section")
#let closing = _page.with("closing")
#let exhibit = _page.with("exhibit")
#let figures = _page.with("figures")
#let focus = _page.with("focus")
#let photo = _page.with("photo")
#let three = _page.with("three")
#let tabular = _page.with("tabular")
#let palette = _page.with("palette")
#let canvas = _page.with("canvas")

// Поддерживаем и #slide[Заголовок][Текст], и начальный заголовок первого уровня.
#let slide(..args) = {
  let pos = args.pos()
  let opts = args.named()
  assert(
    pos.len() in (1, 2),
    message: "Используйте #slide[Текст] или #slide[Заголовок][Текст].",
  )
  if pos.len() == 2 {
    return _page("slide", ..args)
  }
  let body = pos.first()
  if "title" in opts {
    let title = opts.remove("title")
    return _page("slide", title, body, ..opts)
  }
  if type(body) == content {
    let items = if body.func() == [].func() { body.children } else { (body,) }
    let i = items.position(x => x.func() not in ([ ].func(), parbreak))
    if i != none {
      let first = items.at(i)
      if first.func() == heading and first.depth == 1 {
        return _page("slide", first.body, items.slice(i + 1).join([]), ..opts)
      }
    }
  }
  _page("canvas", body, ..opts)
}

// Совместимость с обращениями из старого стартового файла.
#let title-slide(..args) = {
  let pos = args.pos()
  assert(pos.len() <= 1)
  let caption = pos.at(0, default: [])
  cover(caption: if caption == [] { auto } else { caption }, ..args.named())
}

#let final-slide(..args) = {
  let pos = args.pos()
  assert(pos.len() <= 1)
  let body = pos.at(0, default: [])
  closing(body: if body == [] { none } else { body }, ..args.named())
}
