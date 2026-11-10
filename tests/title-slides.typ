#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ" as a2i
#import "/themes/personal.typ" as personal

#let personal-mode = sys.inputs.at("theme", default: "a2i") == "personal"
#let theme = if personal-mode { personal.personal-theme } else { a2i.a2i-theme }
#let title-slide = if personal-mode { personal.title-slide } else { a2i.title-slide }

#show: theme.with(
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(title: [Default title], author: [Default author], date: [Default date]),
)

// Observe rendered text through locatable metadata for regression checks.
#show text: it => [#metadata(it.text) <observed-text>#it]

#title-slide()

== First meeting
Content before the repeated title.

#title-slide(title: [Second meeting], author: [Another author], date: [4 November 2026])

== Second meeting content
Content after the repeated title.

#title-slide()

== Third meeting
The default metadata still applies.

#title-slide(title: [Datetime meeting], date: datetime(year: 2026, month: 11, day: 5))
