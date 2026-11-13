#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ" as a2i
#import "/themes/personal.typ" as personal
#import "/themes/slide-subtitles.typ": current-slide-subtitle
#import "/themes/slide-sources.typ": current-slide-sources

#let personal-mode = sys.inputs.at("theme", default: "a2i") == "personal"
#let theme = if personal-mode { personal.personal-theme } else { a2i.a2i-theme }
#let title-slide = if personal-mode { personal.title-slide } else { a2i.title-slide }
#let focus-slide = if personal-mode { personal.focus-slide } else { a2i.focus-slide }
#let slide-subtitle = if personal-mode { personal.slide-subtitle } else { a2i.slide-subtitle }
#let slide-source = if personal-mode { personal.slide-source } else { a2i.slide-source }

#show: theme.with(
  font: sys.inputs.at("font", default: if personal-mode { "Routed Gothic" } else { "Charter" }),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(title: [Reveal checks], author: [A2I]),
)

#title-slide(title-size: 28pt)

#set math.equation(numbering: "(1)")

== Equations and references

#slide-subtitle[Equation context]
#context [#metadata(current-slide-subtitle()) <observed-subtitle>]
#slide-source[#link("https://example.com/first")[First source]]
#slide-source[Second source]
#context [#metadata(current-slide-sources()) <observed-sources>]

Persistent text.#metadata(none) <persistent-anchor>

#pause

$ f(x) = x^2 $

Revealed reference.#footnote[This reference appears after the pause.]

#uncover("3-")[Third stage.]

== Columns

#slide(composer: (1fr, 1fr))[
  #context [#metadata(current-slide-subtitle()) <observed-subtitle>]
  #context [#metadata(current-slide-sources()) <observed-sources>]
  Left column.

  #pause

  Left column, second stage.
][
  Right column.
]

#focus-slide[Done]
