#import "@preview/touying:0.8.0": *
#import "/themes/personal.typ": slide-subtitle, title-slide
#import "/themes/supervision.typ": supervision-theme

#show: supervision-theme

// The master imports this content without the standalone show rule.
#let slides = [
#title-slide(date: [4 November 2026])

== Last Week
#slide-subtitle[World Models Bootcamp]
Was in the middle of the world models bootcamp
- Previously got a model starting to train up to mean 800 reward or so - wanted to beat Schmidhuber
- Investigating crash in critic performance
- Running into really slow training issues on ARC

#v(0.8em)
#image("assets/arc-latest-checkpoint-rewards.png", width:60%)

== This Week
#slide-subtitle[Ha & Schmidhuber Defeated!]
With improved settings, beats Ha & Schmidhuber in about 4 hours of training. Peaked at 920 mean reward after 7 hours.

#only(1)[#image("assets/00342000-policy-raw-default-eval-50fps.gif", width: 50%)]
#only(2)[
  #v(3em)
  #cols[
    #image("assets/f3bqo4fm-mean-to-peak.png", width: 90%)][
    #image("assets/f3bqo4fm-peak-mean-rewards-histogram.png", width: 90%)]
]



== This Week
#slide-subtitle[Finishing up bootcamp]
Improved training speed
- Fixed ARC issues; actually not to do with CPU clockspeed - it was due to `gymnasium` copying fonts over the network every time the environments were loaded. Vibecoded a HUD-less renderer which cut environment step runtime from 30m to 20s.
- Learned about and implemented mixed-precision training. `bf16` on most layers during inference, `f32` for backprop and loss calculations. Improved training speed by about 1.7x

#image("assets/arc-training-speed.pdf", height: 60%)

== This Week
#slide-subtitle[Manchester AI Symposium and Reading]
- Snuck into an Ellis symposium in Manchester between Ellison Insitute and Manchester AI CDT. Good talks on causal representation learning, JEPA and optimisers.
- Also read some more of the papers mentioned in the RG (objective mismatch, replay buffers vs world models, reaching through latent space).


== Possible next steps

- Run the Dreamer implementation on more environments (e.g. Joe's MJLab block stacking env)
- Learn about differentiable simulation
  - Write a minimal differentiable simulator (just a pendulum or something)
- Hierarchy: learn about options and figure out #link("https://arxiv.org/pdf/2610.03604")[Alberta's options learning paper]
- Block stacking stuff:
  - Improvements to FoundationPose
    - Multi-object tracking
    - Compile SAM3 for faster initial registration
    - Test on Frank - do we struggle due to low resolution of the depth camera?
  - Start coming up with approach
    - Test some policy training in sim?
]

#slides
