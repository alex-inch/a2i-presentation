// Master supervision deck. Append each new meeting below to keep the shared URL fixed.
#import "@preview/touying:0.8.0": *
#import "/themes/personal.typ": personal-theme

#show: personal-theme.with(
  font: sys.inputs.at("font", default: "Routed Gothic"),
  math-font: sys.inputs.at("math-font", default: "Lete Sans Math"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [Supervision meeting],
    subtitle: [Research progress and discussion],
    author: [Alex Inch],
  ),
)

// compile.sh supplies a meeting filename when building a single dated file.
#let meeting = sys.inputs.at("meeting", default: none)
#if meeting != none {
  include meeting
} else {
  include "nov_4.typ"
  include "oct_28.typ"
}
