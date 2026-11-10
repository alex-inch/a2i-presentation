// A subtitle belongs to its rendered page, so it repeats across reveals and
// cannot leak onto the next slide when that slide has no subtitle.
#let slide-subtitle(body) = [#metadata(body) <slide-subtitle>]

// Call from a context expression, such as the page background.
#let current-slide-subtitle() = {
  let page = here().page()
  let subtitles = query(<slide-subtitle>).filter(it => it.location().page() == page)
  if subtitles.len() > 0 { subtitles.first().value } else { none }
}
