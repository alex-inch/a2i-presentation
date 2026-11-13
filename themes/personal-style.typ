// Drawing-sheet typography and layout for the personal Touying theme.
#import "slide-sources.typ": source-footer
#let paper = rgb("f7f4eb")
#let ink = rgb("343633")
#let muted-ink = rgb("73756c")
#let rule-ink = rgb("b5b4a7")
#let accent = rgb("526d68")
#let slide-width = 320mm
#let slide-height = 180mm
#let side-margin = 14mm

#let personal-style(font: "Routed Gothic", math-font: "Lete Sans Math", code-font: "Iosevka", text-size: 20pt, body) = {
  set text(font: font, size: text-size, fill: ink)
  show math.equation: set text(font: math-font)
  show raw: set text(font: code-font)
  show image: align.with(center + bottom)
  // Routed Gothic has no bold face; a muted accent keeps strong text distinct.
  show strong: set text(fill: accent)
  set par(justify: false, leading: 0.45em, spacing: 0.65em)
  set list(indent: 0.8em, body-indent: 0.5em, spacing: 0.45em)
  set enum(indent: 0.8em, body-indent: 0.5em, spacing: 0.45em)
  set footnote.entry(separator: line(length: 24mm, stroke: 0.5pt + rule-ink), clearance: 0.5em, gap: 0.35em)
  show footnote.entry: set text(size: 12pt)
  body
}

// Hairline rules with short datum ticks, kept outside the content area.
#let sheet-rule(width: slide-width - 2 * side-margin, color: rule-ink) = box(width: width)[
  #line(length: width, stroke: 0.55pt + color)
  #place(top + left, dy: -1.5mm, line(end: (0mm, 3mm), stroke: 0.55pt + color))
  #place(top + right, dy: -1.5mm, line(end: (0mm, 3mm), stroke: 0.55pt + color))
]

#let personal-header(title, subtitle: none, width: slide-width - 2 * side-margin) = block(width: width)[
  #block(height: 27mm, width: width, align(left + horizon)[
    #text(size: 28pt, fill: ink, title)
    #if subtitle != none [
      #v(1.2mm)
      #text(size: 15pt, fill: muted-ink, subtitle)
    ]
  ])
  #sheet-rule(width: width, color: ink)
]

#let personal-footer(number, sources: []) = source-footer(
  number, sources: sources, source-fill: muted-ink, number-fill: muted-ink,
)

#let personal-title-sheet(width: slide-width, height: slide-height, color: rule-ink) = block(width: width, height: height)[
  #place(top + left, dx: side-margin, dy: 14mm, sheet-rule(width: width - 2 * side-margin, color: color))
  #place(top + left, dx: side-margin, dy: height - 16mm, sheet-rule(width: width - 2 * side-margin, color: color))
]

#let personal-title-content(title: [], subtitle: none, author: [], affiliation: [], date: [], title-size: 36pt) = block(width: 260mm)[
  #set par(leading: 0.35em)
  #text(size: title-size, title)
  #if subtitle != none [
    #v(3mm)
    #text(size: 22pt, fill: muted-ink, subtitle)
  ]
  #v(12mm)
  #text(size: 19pt, author)
  #if affiliation != [] and affiliation != none [
    #v(1mm)
    #text(size: 17pt, fill: muted-ink, affiliation)
  ]
  #v(5mm)
  #text(size: 17pt, fill: muted-ink, date)
]
