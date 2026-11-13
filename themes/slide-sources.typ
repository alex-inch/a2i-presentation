// Attribution is metadata, so it takes no space in the slide body. Query only
// the rendered page to follow reveals and avoid leaking into the next slide.
#let slide-source(body) = [#metadata(body) <slide-source>]

// Call from a context expression, such as the page footer.
#let current-slide-sources() = {
  let page = here().page()
  let sources = query(<slide-source>)
    .filter(it => it.location().page() == page)
    .map(it => it.value)
  if sources.len() > 0 { sources.join([; ]) } else { [] }
}

// An inline, zero-height box shares the number's baseline. Longer sources
// wrap upward within their own column, leaving the page number in place.
#let source-footer(number, sources: [], source-fill: black, number-fill: black) = block(width: 100%)[
  #set text(size: 14pt)
  #set par(justify: false, leading: 0.3em, spacing: 0pt)
  #box(width: 100% - 16mm, height: 0pt)[
    #place(bottom + left, block(width: 100%)[
      #set text(size: 11pt, fill: source-fill, bottom-edge: "baseline")
      #sources
    ])
  ]#h(1fr)#text(fill: number-fill, number)
]
