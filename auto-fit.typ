// Fit ordinary slide bodies after Touying has resolved reveals and columns.
// Title and focus slides call touying-slide directly and keep their own layout.
#import "@preview/touying:0.8.0": touying-slide-wrapper, touying-slide, config-common, utils, cols

#let shrink-body(body) = layout(size => {
  let natural = measure(pdf.artifact(block(width: size.width, body)))
  if natural.height <= size.height {
    return body
  }
  let original-size = text.size
  let resized(factor) = {
    // Resize text directly so footnotes stay in the PDF's main structure tree.
    set text(size: original-size * factor)
    show image: it => align(center + bottom,
      scale(factor * 100%, origin: top + left, reflow: true, it))
    body
  }
  let fits(factor) = measure(
    pdf.artifact(block(width: size.width, resized(factor))),
  ).height <= size.height
  let lower = 0.01
  let upper = 1.0
  // Find the largest fitting size without enlarging sparse slides.
  for _ in range(12) {
    let middle = (lower + upper) / 2
    if fits(middle) { lower = middle } else { upper = middle }
  }
  resized(lower)
})

#let auto-fit-slide(config: (:), repeat: auto, setting: body => body, composer: auto, ..bodies) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  let fit = self.at("auto-fit", default: true)
  if fit {
    // Touying's overflow measurement gives the fitter an unbounded container.
    // The fitter itself constrains the body to the available slide area.
    self = utils.merge-dicts(self, config-common(detect-overflow: false))
  }
  let compose = if composer == auto { self.at("default-composer", default: auto) } else { composer }
  touying-slide(
    self: self,
    repeat: repeat,
    setting: setting,
    composer: (..parts) => {
      let content = if type(compose) == function {
        compose(..parts)
      } else {
        cols(lazy-layout: false, columns: compose, ..parts)
      }
      if fit {
        shrink-body(content)
      } else {
        content
      }
    },
    ..bodies,
  )
})
