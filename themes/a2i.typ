// A2I theme for Touying. Slide parsing, reveals, and counters belong to Touying.
#import "@preview/touying:0.8.0": *
#import "a2i-brand.typ": *
#import "slide-subtitles.typ": slide-subtitle, current-slide-subtitle
#import "slide-sources.typ": slide-source, current-slide-sources
#import "auto-fit.typ": auto-fit-slide

#let a2i-theme(font: "Charter", auto-fit: true, ..args, body) = {
  show: a2i-style.with(font: font)
  show: touying-slides.with(
    config-page(
      width: slide-width,
      height: slide-height,
      margin: (left: side-margin, right: side-margin, top: 44mm, bottom: 15mm),
      fill: white,
      header: none,
      footer: context place(top + left, dy: 6mm,
        a2i-footer(utils.slide-counter.display(), sources: current-slide-sources())),
      footer-descent: 0pt,
      background: context [
        #place(top + left, dx: side-margin, dy: 7mm,
          a2i-header(utils.display-current-heading(depth: 2), subtitle: current-slide-subtitle()))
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
    config-colors(primary: oxford-blue, neutral-lightest: white, neutral-darkest: black),
    ..args,
  )
  body
}

// Same metadata and config conventions as Touying's built-in themes.
#let title-slide(config: (:), title-size: 36pt, ..args) = touying-slide-wrapper(self => {
  let info = self.info + args.named()
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      // This layout is positioned absolutely, so measuring flow is not useful.
      config-common(freeze-slide-counter: true, detect-overflow: false),
      config-page(margin: 0pt, header: none, footer: none, background: a2i-title-artwork()),
      config,
    ),
    box(width: 100%, height: 100%, place(top + left, dx: side-margin, dy: 37mm,
      a2i-title-content(
        title: info.title,
        subtitle: info.subtitle,
        author: info.author,
        affiliation: info.institution,
        date: utils.display-info-date(self + (info: info)),
        title-size: title-size,
      ))),
  )
})

#let focus-slide(config: (:), background: auto, foreground: white, body) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true, detect-overflow: false),
      config-page(
        margin: 0pt,
        header: none,
        footer: none,
        background: none,
        fill: if background == auto { self.colors.primary } else { background },
      ),
      config,
    ),
    box(width: 100%, height: 100%,
      place(center + horizon, text(fill: foreground, size: 30pt, emph(body)))),
  )
})
