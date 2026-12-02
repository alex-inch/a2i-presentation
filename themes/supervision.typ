// Shared setup for standalone meetings and the combined supervision deck.
#import "@preview/touying:0.8.0": *
#import "personal.typ": personal-theme

#let supervision-theme = personal-theme.with(
  font: sys.inputs.at("font", default: "Routed Gothic"),
  math-font: sys.inputs.at("math-font", default: "Lete Sans Math"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [Supervision meeting],
    subtitle: [Research progress and discussion],
    author: [Alex Inch],
  ),
)
