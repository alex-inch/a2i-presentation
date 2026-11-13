// Shared visual components for the A2I Touying theme.
#import "slide-sources.typ": source-footer
#let oxford-blue = rgb("002147")
#let slide-width = 320mm
#let slide-height = 180mm
#let side-margin = 14mm
#let logo = image("/assets/a2i-logo.png", alt: "Applied Artificial Intelligence Lab, Oxford Robotics Institute")

#let a2i-style(font: "Charter", text-size: 20pt, body) = {
  set text(font: font, size: text-size, fill: black)
  show math.equation: set text(font: "New Computer Modern Math")
  show image: align.with(center + bottom)
  set par(justify: false, leading: 0.45em, spacing: 0.65em)
  set list(indent: 0.8em, body-indent: 0.5em, spacing: 0.45em)
  set enum(indent: 0.8em, body-indent: 0.5em, spacing: 0.45em)
  set footnote.entry(separator: line(length: 24mm, stroke: 0.5pt + oxford-blue), clearance: 0.5em, gap: 0.35em)
  show footnote.entry: set text(size: 12pt)
  body
}

#let a2i-header(title, subtitle: none, width: slide-width - 2 * side-margin) = block(width: width)[
  // The header logo keeps its grid alignment rather than the slide-image default.
  #show image: it => it
  #grid(
    columns: (1fr, 25mm),
    column-gutter: 6mm,
    align: horizon,
    text(fill: oxford-blue)[
      #text(size: 28pt, title)
      #if subtitle != none [
        #v(1.2mm)
        #text(size: 15pt, fill: rgb("67788d"), subtitle)
      ]
    ],
    logo,
  )
  #v(2mm)
  #line(length: 100%, stroke: 0.8pt + oxford-blue)
]

#let a2i-footer(number, sources: []) = source-footer(
  number, sources: sources, source-fill: rgb("67788d"), number-fill: oxford-blue,
)

#let a2i-title-artwork(width: slide-width, height: slide-height) = block(width: width, height: height)[
  #show image: it => it
  #image("/assets/title-background.pdf", width: width, height: height, fit: "stretch", alt: "A2I, University of Oxford and Oxford Robotics Institute title artwork")
]

#let a2i-title-content(title: [], subtitle: none, author: [], affiliation: [], date: [], title-size: 36pt) = block(width: 145mm)[
  #set text(fill: white)
  #set par(leading: 0.35em)
  #text(size: title-size, title)
  #if subtitle != none [
    #v(3mm)
    #text(size: 22pt, subtitle)
  ]
  #v(12mm)
  #text(size: 19pt, smallcaps(author))
  #v(1mm)
  #text(size: 17pt, emph(affiliation))
  #v(5mm)
  #text(size: 17pt, date)
]
