#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ" as a2i
#import "/themes/personal.typ" as personal

#let personal-mode = sys.inputs.at("theme", default: "a2i") == "personal"
#let theme = if personal-mode { personal.personal-theme } else { a2i.a2i-theme }
#let title-slide = if personal-mode { personal.title-slide } else { a2i.title-slide }
#let focus-slide = if personal-mode { personal.focus-slide } else { a2i.focus-slide }
#let slide-subtitle = if personal-mode { personal.slide-subtitle } else { a2i.slide-subtitle }

#show: theme.with(
  font: sys.inputs.at("font", default: if personal-mode { "Routed Gothic" } else { "Charter" }),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(title: [Automatic fitting checks]),
)

#title-slide()

== A sparse slide

#context [#metadata(text.size) <sparse-size>]
Short content keeps its original size.

== Dense content with an image and footnote
#slide-subtitle[Header size stays fixed#context [#metadata(text.size) <header-size>]]

#context [#metadata(text.size) <dense-size>]

#for i in range(1, 9) {
  list.item[Observation #i: the experiment records a result and identifies the next question to investigate.]
}

An accompanying reference.#footnote[The footnote entry keeps its ordinary styling.]

#image("/presentations/starter/robot-sweeping.jpg", height: 55mm) <fitted-image>

#pause

#for i in range(9, 13) {
  list.item[Observation #i: another result to discuss before the next experiment.]
}

== Explicit columns

#slide(composer: (1fr, 1fr))[
  #for i in range(1, 15) {
    list.item[Observation #i: enough text to exercise fitting within columns.]
  }
][
  #image("/presentations/starter/robot-sweeping.jpg", height: 85mm)
]

== Per-slide opt-out

#slide(config: config-common(auto-fit: false))[
  #context [#metadata(text.size) <fixed-size>]
  This slide keeps its explicit layout.
]

#focus-slide[Done]
