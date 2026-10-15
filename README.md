# A2I presentations in Typst

A reusable A2I theme for Typst 0.15.1 or later, using native Typst with no package dependencies. It follows the supplied Beamer design: 16:9 slides, Oxford blue, Charter text, A2I header branding, and page numbers.

## Start writing

Open `starter.typ`, replace its metadata, and edit the slides. The document wrapper creates the title slide automatically:

```typst
#import "a2i.typ": a2i, slide, closing-slide

#show: a2i.with(
  title: [Your presentation title],
  author: "Your name",
  affiliation: [Applied Artificial Intelligence Lab],
  date: [October 2026],
  font: "Charter",
)

#slide("A clear title", subtitle: [An optional subtitle])[
  Ordinary Typst markup works here.

  - First point
  - Second point
    - A supporting detail

  $ hat(pi): s arrow a $
]

#closing-slide(body: [Questions?])
```

Compile or watch from this folder:

```sh
typst compile starter.typ output/pdf/starter.pdf
typst watch starter.typ output/pdf/starter.pdf
typst compile example.typ output/pdf/example.pdf
```

`example.typ` converts the original December 2021 research presentation, preserving its **eight** slides, wording, equations, footnotes, and photographs. The research content is retained as a historical example. The title artwork has GOALS removed from the actual working asset; there is no runtime mask. The original `beamer.zip` is retained separately.

## Layout helpers

| Helper | Purpose |
| --- | --- |
| `a2i(title:, author:, affiliation:, date:, font:)` | Document setup and automatic title slide. `author` is a string; other visible metadata accepts content. |
| `slide(title, subtitle: none, text-size: 20pt, align: horizon)[body]` | Branded content slide; `align: top` aligns content at the top. |
| `title-slide(title:, author:, affiliation:, date:)` | Additional title slide, when needed. Import it explicitly. |
| `closing-slide(body: [Thank you!], background: none)` | Closing message on Oxford blue, or a supplied image path. |

Use Typst's `grid` for columns, `image` for pictures, and `footnote` for references; the starter demonstrates these. For conditional probabilities, write `pi_theta (a mid(|) s)`: the space after the script keeps the argument outside the subscript.

Content slides reserve space for the logo, heading, and footnotes. Numbering uses physical pages, so the first content slide is page 2; title and closing slides hide their numbers. Long headings may wrap in the header. Keep headings within its height and shorten or explicitly break long title-page text within the left column.

Content is not automatically shrunk. Typst may continue oversized content onto another page: split a dense slide or limit image dimensions explicitly. The converted example uses 18.5-20pt body sizes to fit the original dense slides. Re-render after substantial changes.

## Future Touying or Typslides support

`a2i-brand.typ` owns the colours, dimensions, typography, logos, header/footer components, and title artwork. It does **not** create pages, insert page breaks, or manage slide counters. `a2i.typ` supplies the current native slide engine.

A future package adapter should import the brand module directly, use its components in the package's theme hooks, and let the package control slide creation, overlays, and counters. This will require an adapter and changes to deck setup; it is not a drop-in import switch. Do not combine both engines' document wrappers.

[Touying](https://typst.app/universe/package/touying/) is the recommended candidate for `pause`, `uncover`, `only`, and staged equation/diagram reveals. In the normal paged workflow, these are successive page states advanced by presentation controls; smooth timed animation depends on the export/presenter. [Typslides](https://typst.app/universe/package/typslides/) focuses on simpler slide layouts and themes. No external package is imported or downloaded by the supplied decks, and no animation API is implemented here.
