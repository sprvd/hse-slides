#import "@local/hse-slides:1.0.0": *

#let title = "Название доклада"
#let author = "Имя Фамилия"
#set document(title: title, author: author)

#show: presentation.with(
  title: title,
  short: [Краткое название],
  author: author,
  unit: [Название факультета],
  subtitle: [Тема семинара],
  date: [Москва, 2026],
  sizes: brand,
)

// Светлый титул — #cover(dark: false). Градиент — #cover(style: "brand").
#cover()

#slide[
  = Вопрос исследования

  #split[
    *Задача*

    Какой вопрос вы проверяете и почему он важен?
  ][
    *Метод*

    Какие данные вы собрали и как проверили гипотезу?
  ]
]

#section([Результаты], number: [01])

#exhibit([Сравнение двух групп], note: [Условные данные])[
  Сравните результаты групп. Укажите общую единицу измерения и объясните, как интерпретировать разницу.
][
  #bars(
    (([Группа А], 55), ([Группа Б], 75)),
    limit: 100,
    suffix: "%",
    highlight: 2,
  )
]

#focus[Выводы][
  Опишите ограничения исследования и условия, при которых вывод применим.
][
  Сформулируйте главный результат в одном предложении.
]

#closing(body: [#author \ #link("mailto:name@example.org")])
