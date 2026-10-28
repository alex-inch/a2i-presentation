#import "@preview/touying:0.8.0": *
#import "/personal.typ": focus-slide, personal-theme, slide-subtitle, title-slide
#show image: align.with(center + bottom)
#show: personal-theme.with(
  font: sys.inputs.at("font", default: "Routed Gothic"),
  math-font: sys.inputs.at("math-font", default: "Lete Sans Math"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [Supervision meeting],
    subtitle: [Research progress and discussion],
    author: [Alex Inch],
    date: [28 October 2026],
  ),
)

#title-slide()

== World Models Bootcamp
#slide-subtitle[Implementing and training Dreamer]
- Written by hand in JAX/NNX
- Included fast implementations of the training loop, reward scaling, replay buffer, TD($lambda$), truncated normal distribution, adaptive gradient clipping...
- And lots of debugging
- Learns fully online, cycling between policy learning in 'imagination' and environment interaction

#image("assets/00081600-context50-slides-50fps.gif")

// == World Models Bootcamp
// #slide-subtitle[Lots of debugging]

// Solving a 'babbling' issue where the model spams opposing actions (like throttle + brake) and doesn't actually do anything.
// - Increased discount rate ($gamma -> 0.997$)
// - Tuning exploration term (too high - it gets stuck in a local minimum)
// - Longer training
// - First thought was to try to slow temporal abstraction (ie. Joe suggested frame skip) - would that improve it?

== World Models Bootcamp
#slide-subtitle[Imagination Rollouts]
//TODO: figure this out - would be interesting
- Only trained on next-step prediction but seems coherent for up to 50 steps (depending on the duration of conditioning frames)
- Would be cool to compute the difference in runtime - how many environment steps can we simuluate per second using the world model, vs. the simulator.

#alternatives[#image("assets/00081600-conditioning-50fps.gif")][#image("assets/arc-conditioning-length.png")]


== World Models Bootcamp
#slide-subtitle[ARC and SLURM]
- The good: Model learning step is 6x faster than local
- The bad: Environment interaction is 10x slower.
  - Unclear on the problem: maybe memcopies between CPU and GPU or the CPU clockspeed?
  - Maybe easier to stick to GPU-accelerated environments like MuJoCoWarp, MJLab, IsaacLab
- The ugly: I didn't checkpoint often enough, and the SLURM job timed out - lost an hour of training and had to restart from scratch...
  - Checkpoint more often, and make training resumable

#image("assets/slower-training.png", width: 83%)

== World Models Bootcamp
#slide-subtitle[U-Shaped Learning]

Because you're co-training everything, the models have to learn to predict the right targets for the actor to minimise, so the losses are actually growing for most of training.

#only(1)[
  #v(2em)
  #image("assets/loss-curves.png", width: 90%)
]
#only(2)[
  #v(-0.5em)
  #image("assets/wm-loss-curves2.png.png", width: 80%)
]

== Possible next steps

- Run a proper hyperparameter sweep for the Dreamer model. Ha & Schmidhuber got a mean of 900, which should be beatable with better tuning (e.g. actor learning rate).

#v(3em)
#cols[
  #image("assets/arc-checkpoint-iqm.png")
][
  #image("assets/arc-latest-checkpoint-rewards.png")
]


== Possible next steps

- Run the Dreamer implementation on more environments (e.g. Joe's MJLab block stacking env)
- Learn about differentiable simulation
  - Write a minimal differentiable simulator (just a pendulum or something)
  - Can I get the Dreamer actor to train with analytic gradients? Does that improve actor learning?
- Hierarchy: learn about options and figure out #link("https://arxiv.org/pdf/2610.03604")[Alberta's options learning paper]
- Block stacking stuff:
  - Improvements to FoundationPose
    - Multi-object tracking
    - Compile SAM3 for faster initial registration
    - Test on Frank - do we struggle due to low resolution of the depth camera?
  - Start coming up with approach
    - Test some policy training in sim?
