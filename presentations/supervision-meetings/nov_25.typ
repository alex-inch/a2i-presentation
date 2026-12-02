#import "@preview/touying:0.8.0": *
#import "/themes/personal.typ": slide-subtitle, title-slide
#import "/themes/supervision.typ": supervision-theme

#show: supervision-theme

// The master imports this content without the standalone show rule.
#let slides = [
  #title-slide(date: [25 November 2026])

  == Last Week
  #slide-subtitle[World Models Bootcamp]
  TODOs from last meeting
  - ROS2 Migration
    - _Compliant controller implementation - porting Alex Mitchell's old joint/task space controller_
    - _Bugfixes - got Cartesian tracker working for teleop_
    - _Still 15+ bugs to ferret out in the tracker_
    - _Currently working on figuring out why the Tesollo randomly become unresponsive (with no obvious status change)_
  - Learn about differentiable simulation
    - _Metz et. al argue that first order gradients are often algorithmically useless because of vanishing/exploding gradients, extreme curvature of the loss landscape over long horizons, lack of smoothing_
    - _SuperMimic addresses those problems via: truncated BPTT rollouts with a terminal value function, TD($lambda$) for a more stable target (mix of MC and bootstrapping), computing gradients over parallel envs for smoothing (nb. Dreamer did all of these things too)._
  // - Hierarchy: learn about options and figure out #link("https://arxiv.org/pdf/2610.03604")[Alberta's options learning paper] - what is the link to mechanisms?
  - Block stacking:
    - _Set up with MjLab and running some early tests._
    - _Initial idea from Joe: collect some demonstration data with CEM-MPC and try to SuperMimic it_
    - Remaining work to be done on FoundationPose (Multi-Object, SAM3 speed, Frank Test, ROS2 interface)

  Other things:

  - Visited Culham!
    - _Lots of 'Policy Envy' - motion was so clean_
    - _Good to get a sense of the kinds of tasks being looked at by UKAEA. Lots of very precise manipulation via teleop, but still mostly using parallel grippers._

]
#slides
