// Native Typst slide engine. Import a2i-brand.typ directly for other engines.
#import "a2i-brand.typ": *

#let title-slide(title: [], author: "", affiliation: [], date: []) = page(
  width: slide-width,
  height: slide-height,
  margin: 0pt,
  header: none,
  footer: none,
  numbering: none,
  background: a2i-title-artwork(),
)[
  #place(top + left, dx: side-margin, dy: 37mm,
    a2i-title-content(title: title, author: author, affiliation: affiliation, date: date))
]

// The document wrapper creates the title slide automatically.
#let a2i(title: [], author: "", affiliation: [], date: [], font: "Charter", body) = {
  set document(title: title, author: author)
  set page(width: slide-width, height: slide-height, fill: white)
  a2i-style(font: font)[
    #title-slide(title: title, author: author, affiliation: affiliation, date: date)
    #body
  ]
}

#let slide(title, subtitle: none, text-size: 20pt, align: horizon, body) = page(
  width: slide-width,
  height: slide-height,
  margin: (left: side-margin, right: side-margin, top: 39mm, bottom: 15mm),
  header: none,
  footer: none,
  numbering: none,
  background: [
    #place(top + left, dx: side-margin, dy: 7mm, a2i-header(title, subtitle: subtitle))
    #place(bottom + right, dx: -side-margin, dy: -5mm, context a2i-footer(counter(page).display()))
  ],
)[
  #set text(size: text-size)
  #std.align(align, body)
]

#let closing-slide(body: [Thank you!], background: none) = page(
  width: slide-width,
  height: slide-height,
  margin: 0pt,
  header: none,
  footer: none,
  numbering: none,
  fill: oxford-blue,
  background: if background != none {
    image(background, width: slide-width, height: slide-height, fit: "cover", alt: "Closing slide photograph")
  },
)[
  #place(center + bottom, dy: -24mm, text(fill: white, size: 30pt, emph(body)))
]
