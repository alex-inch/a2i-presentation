#import "@preview/touying:0.8.0": *
#import "/themes/personal.typ": slide-subtitle, title-slide
#import "/themes/supervision.typ": supervision-theme

#show: supervision-theme

// The master imports this content without the standalone show rule.
#let slides = [
#title-slide(date: [18 November 2026])

== Last Week
#slide-subtitle[World Models Bootcamp]
TODOs from last meeting
- Run the Dreamer implementation on more environments (e.g. Joe's MJLab block stacking env)
  - _Implemented proprioceptive inputs as prep_
- Learn about differentiable simulation
  - _Wrote a simple differentiable simulator of a pendulum. Tested sys id and simple torque-sequence optimisation. Worked through the maths of analytic policy gradients._
- Block stacking:
  - _Lit Review on MBRL applied to real robots presented to the RG._
  - _Remaining work to be done on FoundationPose (Multi-Object, SAM3 speed, Frank Test, ROS interface)_
- Hierarchy: learn about options and figure out #link("https://arxiv.org/pdf/2610.03604")[Alberta's options learning paper]
  - _Not yet_

== Differentiable Simulation

#only(1)[
  Simple JAX sim of a pendulum to play around with.
  #image("assets/nov_18/pendulum.gif")
]
#only(2)[
  Can do simple sys id via backprop through the system dynamics
  #image("assets/nov_18/system_identification.gif")
]
#only(3)[
  Tested optimising a full torque sequence $(u_1, u_2, ..., u_T)$ via backprop to minimise a cost function:
  $ cal(L) = 1 - cos(theta_"candidate" - theta_"desired") $
  #image("assets/nov_18/fixed-torque.png")
]

== Block Stacking

Some interesting notes that surfaced from the lit review as far as steps people are taking to get world models onto real robots:

+ Privileged Information
+ Imitation Learning for a prior
+ Mix of sim and real data
+ Integrating knowledge of a robot's Lagrangian dynamics to scaffold learning

Remaining questions:

- How are we going to learn a policy with such high-dimensional controllers (7-dof arms, 18-dof hands -> 50-dof full bimanual stack)
- Do we need to do reward shaping to the degree other papers do? E.g. DayDreamer has something like 5 reward terms which are all gated after one another. SuperMimic uses 8 reward terms with individual weights.
- Do these methods work for longer-horizon tasks like RAMP?
- Can we improve reliability by using the world model to replay from failure states (there is a paper that does this - Rollback)

== Next steps

- ROS2 Migration
  - Have been learning about the codebase, figuring out potential angle: rigid and compliant share one fixed stack, with difference of velocity or effort commands. Confirm with Joe & Markus and start implementing.
- Learn about differentiable simulation
  - Read up more on the failures (Luke Metz paper from Theo) and the more recent successes: Why does SuperMimic work where most first-order gradient methods had been failing before? What does SHAC do to stabilise learning from first-order gradients?
- Hierarchy: learn about options and figure out #link("https://arxiv.org/pdf/2610.03604")[Alberta's options learning paper] - what is the link to mechanisms?
- Block stacking:
  - Coming up with approach
  - Remaining work to be done on FoundationPose (Multi-Object, SAM3 speed, Frank Test, ROS interface)
]

#slides
