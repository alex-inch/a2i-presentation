#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ": a2i-theme, title-slide, focus-slide, slide-subtitle

#show: a2i-theme.with(
  font: sys.inputs.at("font", default: "Charter"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [Your presentation title],
    author: [Your name],
    institution: [Applied Artificial Intelligence Lab],
    date: [October 2026],
  ),
)

// Change the title size with #title-slide(title-size: 30pt).
#title-slide()

== Your first slide

// Optional subtitle above the header rule: #slide-subtitle[More context]

Start with the main point you want your audience to remember.

#pause

- Write slide content using ordinary Typst markup.
- Use *bold* and _emphasis_ to highlight key ideas.
  - Nested lists are styled automatically.
- Add another slide with a `== Heading`.

== Two columns

#cols(gutter: 12mm)[
  *The question*

  What should the agent do next?

  #image("robot-sweeping.jpg", height: 57mm, alt: "Robot sweeping the floor")
][
  *The model*

  A policy maps a state to an action:

  $ hat(pi): s arrow a $

  Add references with a standard footnote.#footnote[Replace this with your source.]
]

#focus-slide[Thank you!]
