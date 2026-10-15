#import "a2i.typ": a2i, slide, closing-slide

// Replace the metadata below. The title slide is created automatically.
// For a portable font: font: "Libertinus Serif", or --input font="Libertinus Serif".
#show: a2i.with(
  title: [Your presentation title],
  author: "Your name",
  affiliation: [Applied Artificial Intelligence Lab],
  date: [October 2026],
  font: sys.inputs.at("font", default: "Charter"),
)

#slide("Your first slide", subtitle: [An optional subtitle])[
  Start with the main point you want your audience to remember.

  - Write slide content using ordinary Typst markup.
  - Use *bold* and _emphasis_ to highlight key ideas.
    - Nested lists are styled automatically.
  - Add another slide with `#slide("Title")[...]`.
]

#slide("Two columns")[
  #grid(
    columns: (1fr, 1fr),
    gutter: 12mm,
    align: top,
    [
      *The question*

      What should the agent do next?

      #image("assets/robot-sweeping.jpg", height: 57mm, alt: "Robot sweeping the floor")
    ],
    [
      *The model*

      A policy maps a state to an action:

      $ hat(pi): s arrow a $

      Add references with a standard footnote.#footnote[Replace this with your source.]
    ],
  )
]

#closing-slide()
