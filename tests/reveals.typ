#import "@preview/touying:0.8.0": *
#import "/a2i.typ": a2i-theme, title-slide, focus-slide

#show: a2i-theme.with(
  font: sys.inputs.at("font", default: "Charter"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(title: [Reveal checks], author: [A2I]),
)

#title-slide(title-size: 28pt)

#set math.equation(numbering: "(1)")

== Equations and references

Persistent text.#metadata(none) <persistent-anchor>

#pause

$ f(x) = x^2 $

Revealed reference.#footnote[This reference appears after the pause.]

#uncover("3-")[Third stage.]

== Columns

#slide(composer: (1fr, 1fr))[
  Left column.

  #pause

  Left column, second stage.
][
  Right column.
]

#focus-slide[Done]
