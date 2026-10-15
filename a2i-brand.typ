// Shared A2I branding. These components do not create pages or own counters.
// A future Touying/Typslides theme can import this module directly.
#let oxford-blue = rgb("002147")
#let slide-width = 320mm
#let slide-height = 180mm
#let side-margin = 14mm
#let logo = image("assets/a2i-logo.png", alt: "Applied Artificial Intelligence Lab, Oxford Robotics Institute")

#let a2i-style(font: "Charter", text-size: 20pt, body) = {
  set text(font: font, size: text-size, fill: black)
  show math.equation: set text(font: "New Computer Modern Math")
  set par(justify: false, leading: 0.45em, spacing: 0.65em)
  set list(indent: 0.8em, body-indent: 0.5em, spacing: 0.45em)
  set enum(indent: 0.8em, body-indent: 0.5em, spacing: 0.45em)
  // Beamer also reduces the size of nested lists.
  show list: it => {
    set text(size: 0.93em)
    it
  }
  show enum: it => {
    set text(size: 0.93em)
    it
  }
  set footnote.entry(separator: line(length: 24mm, stroke: 0.5pt + oxford-blue), clearance: 0.5em, gap: 0.35em)
  show footnote.entry: set text(size: 12pt)
  body
}

#let a2i-header(title, subtitle: none, width: slide-width - 2 * side-margin) = block(width: width)[
  #grid(
    columns: (1fr, 25mm),
    column-gutter: 6mm,
    align: horizon,
    text(fill: oxford-blue)[
      #text(size: 28pt, title)
      #if subtitle != none [
        #v(1.2mm)
        #text(size: 15pt, subtitle)
      ]
    ],
    logo,
  )
  #v(2mm)
  #line(length: 100%, stroke: 0.8pt + oxford-blue)
]

#let a2i-footer(number) = text(size: 14pt, fill: oxford-blue, number)

#let a2i-title-artwork(width: slide-width, height: slide-height) = block(width: width, height: height)[
  #image("assets/title-background.pdf", width: width, height: height, fit: "stretch", alt: "A2I, University of Oxford and Oxford Robotics Institute title artwork")
]

#let a2i-title-content(title: [], author: [], affiliation: [], date: []) = block(width: 145mm)[
  #set text(fill: white)
  #set par(leading: 0.35em)
  #text(size: 36pt, title)
  #v(12mm)
  #text(size: 19pt, smallcaps(author))
  #v(1mm)
  #text(size: 17pt, emph(affiliation))
  #v(5mm)
  #text(size: 17pt, date)
]
