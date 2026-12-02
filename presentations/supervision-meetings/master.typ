// Import each meeting's unstyled slides so the theme and counters apply once.
#import "/themes/supervision.typ": supervision-theme

#show: supervision-theme

// Optional compatibility entry point for selecting a single meeting.
#let meeting = sys.inputs.at("meeting", default: none)
#if meeting != none {
  import meeting as selected
  selected.slides
} else {
  import "dec_2.typ" as dec-2
  import "nov_25.typ" as nov-25
  import "nov_18.typ" as nov-18
  import "nov_4.typ" as nov-4
  import "oct_28.typ" as oct-28
  dec-2.slides
  nov-25.slides
  nov-18.slides
  nov-4.slides
  oct-28.slides
}
