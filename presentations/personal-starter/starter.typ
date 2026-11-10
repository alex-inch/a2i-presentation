#import "@preview/touying:0.8.0": *
#import "/themes/personal.typ": personal-theme, title-slide, focus-slide, slide-subtitle

#show: personal-theme.with(
  font: sys.inputs.at("font", default: "Routed Gothic"),
  math-font: sys.inputs.at("math-font", default: "Lete Sans Math"),
  code-font: sys.inputs.at("code-font", default: "Iosevka"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [Models, signals and feedback],
    subtitle: [Notes on a simple dynamical system],
    author: [Your name],
    date: [October 2026],
  ),
)

// Copy this folder for a personal talk, then replace the example content.
#title-slide()

== The model

// Optional subtitle above the header rule: #slide-subtitle[More context]

A model predicts the next state from the current state and an input:

$ hat(x)_(t+1) = f_theta (x_t, u_t) $

#pause

- The state $x_t$ describes the system at time $t$.
- The input $u_t$ changes how the system evolves.
- The parameters $theta$ determine the model's predictions.

== Prediction and error

#cols(gutter: 12mm)[
  *Prediction*

  For a linear system, the update has the form

  $ hat(x)_(t+1) = bold(A) x_t + bold(B) u_t. $

  The matrices describe how the state and input affect the next step.
][
  *Error*

  Compare predictions with observations:

  $ cal(L)(theta) = 1/N sum_(i=1)^N norm(x_i - hat(x)_i)^2. $

  Smaller values indicate a closer fit.#footnote[Mean squared prediction error over $N$ observations.]
]

#focus-slide[Questions?]
