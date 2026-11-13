// Personal counterpart to a2i.typ, with the same Touying slide conventions.
#import "@preview/touying:0.8.0": *
#import "personal-style.typ": *
#import "slide-subtitles.typ": slide-subtitle, current-slide-subtitle
#import "slide-sources.typ": slide-source, current-slide-sources
#import "auto-fit.typ": auto-fit-slide

#let personal-theme(font: "Routed Gothic", math-font: "Lete Sans Math", code-font: "Iosevka", auto-fit: true, ..args, body) = {
  show: personal-style.with(font: font, math-font: math-font, code-font: code-font)
  show: touying-slides.with(
    config-page(
      width: slide-width,
      height: slide-height,
      margin: (left: side-margin, right: side-margin, top: 44mm, bottom: 15mm),
      fill: paper,
      header: none,
      footer: context place(top + left, dy: 6mm,
        personal-footer(utils.slide-counter.display(), sources: current-slide-sources())),
      footer-descent: 0pt,
      background: context [
        #place(top + left, dx: side-margin, dy: 7mm,
          personal-header(utils.display-current-heading(depth: 2), subtitle: current-slide-subtitle()))
      ],
    ),
    config-common(
      slide-fn: auto-fit-slide,
      auto-fit: auto-fit,
      slide-level: 2,
      breakable: false,
      show-strong-with-alert: false,
      scale-list-items: 0.93,
      zero-margin-header: false,
      zero-margin-footer: false,
    ),
    config-colors(primary: accent, neutral-lightest: paper, neutral-darkest: ink),
    ..args,
  )
  body
}

#let title-slide(config: (:), title-size: 36pt, ..args) = touying-slide-wrapper(self => {
  let info = self.info + args.named()
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true, detect-overflow: false),
      config-page(margin: 0pt, header: none, footer: none, background: personal-title-sheet()),
      config,
    ),
    box(width: 100%, height: 100%, place(top + left, dx: side-margin, dy: 37mm,
      personal-title-content(
        title: info.title,
        subtitle: info.subtitle,
        author: info.author,
        affiliation: info.institution,
        date: utils.display-info-date(self + (info: info)),
        title-size: title-size,
      ))),
  )
})

#let focus-slide(config: (:), background: auto, foreground: paper, body) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true, detect-overflow: false),
      config-page(
        margin: 0pt,
        header: none,
        footer: none,
        background: personal-title-sheet(color: foreground.transparentize(65%)),
        fill: if background == auto { ink } else { background },
      ),
      config,
    ),
    box(width: 100%, height: 100%,
      place(center + bottom, dy: -24mm, text(fill: foreground, size: 30pt, emph(body)))),
  )
})
