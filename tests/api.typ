#import "@local/hse-slides:1.0.0": *

#show: presentation.with(
  title: "Attention Is All You Need",
  author: "Daniel",
  total: true,
  auto-cover: true,
)

#slide[
  = Introduction

  Hello, world!
]

#slide[Two columns][
  #split[
    #card[Question][What does each token need?]
  ][
    #callout[The model weights information from other tokens.]
  ]
]

#slide(title: [Single block], dark: true)[
  #metric[87%][Recall]
]

#slide[Free canvas]
#cover(style: "brand")
#final-slide[Daniel]
