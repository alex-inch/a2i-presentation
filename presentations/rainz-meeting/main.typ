#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ": a2i-theme, focus-slide, slide-subtitle, title-slide

#show: a2i-theme.with(
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [World Models for Robotics],
    subtitle: [RAINZ Community Meetings],
    author: [Alex Inch],
    date: [December 2026],
  ),
)

// Copy this folder for a personal talk, then replace the example content.
#title-slide()

== What is a World Model?
// TODO: do we actually need this slide? If so, can we keep it conceptual and just show this quite briefly? Think we'll have to spend more time on explaining the conceptual side

'World models' have their roots in optimal control and reinforcement learning. In the RL frame, we've got a simple situation: state $s$, action $a$, then our world model is some function that predicts the change in state:

$
  s' = f_theta (s, a)
$

That's not a new idea.
- It's existed in control ($x_(t+1) = bold(upright(A)) x_t + bold(upright(B)) u_t$)
- And RL $(p(s'|s, a))$ for decades.

What distinguishes modern _world models_ is basically the scale of the training, and the usage of latent spaces (does SuperMimic train in the latent or state space?).

== Machine Learning to Understand the World

VAE: MNIST - in some sense this model has learned to _understand the problem of image generation._ It's taken the messiness of the input space (pixels) and learned to compress them down into a small amount of information that encodes an understanding of the world in which it operates. In the case of MNIST it's a pretty boring world (tiny black and white pictures of images) - but the underlying capability to simplify data is super sweet!

My argument is that _we_ do the same thing - we develop a simplified representation of the real world model that lets us plan and reason efficiently about the consequences of our actions and disregard irrelevant information for specific tasks.

//TODO: Example MNIST images (this images contain a lot of information right - as an image you need 18x18=784 numbers to represent them)
//TODO: Keenan Crane VAE visualisation (so instead we can say there's actually not that much going on here right. We're representing 784 numbers, but there are loads of possible versions of our 784-dim inputs which make no sense. If we understand the concept of numbers, we can represent it with way less information)
#alternatives[
  #image("assets/mnist_latent_space.png", width: 80%)][
  #image("assets/mnist_latent_space.png", width: 80%)][
  #image("assets/mnist_latent_space.png", width: 80%)
]


== Then show off Dreamer - our world model learns what matters, then our RL agent learns in this space?

Animation - image -> reconstruct image (can we use a consistent visual language for the latent space between the VAE and the Dreamer model) -> roll out in the latent space.

== 

== World Models in Reinforcement Learning?

Explain the idea behind Dreamer. The fundamental goal: we want to learn a model that understands the world in some way.

== OK so what can we do with one of these?

- We can learn (really fast):
  - ie. Dreamer
  - ie. SuperMimic - because we replace a simulator with a neural network, we can train way faster - up to 62x faster than a simulator - that's a big deal for RL agents which benefit a lot from compute scaling.
  - ie. SkyDreamer
- We can evaluate weird scenarios - take a situation in your world model and roll it out 1000 times (and that can be used for training)
- We can plan in them (ie. doing MPC for action selection TD-MPC)
- We can do system identification

== OK so what is my research on?
// TODO: try to get a video of Frank doing a bit of RAMP - take my gorilla thing into the office.

Still TBD. A few directions of interest:

- Manipulation: Most world model research focuses on locomotion rather than manipulation. Locomotion is much easier in some sense - the floor is always the floor. But for manipulating an object, if you do or don't make contact, you're in a whole new regime (e.g. for peg insertion, if the peg does or does not go in).
- Hierarchy: Human learners implement world models at different levels of temporal abstraction - we can reason about the consequences of an action at the low level, like moving your foot 1cm, like taking 'a kick' at goal, or like winning a match of football. For long-horizon tasks, We should be able to train world models which can compress varying levels of temporal abstraction.
- Composition: in the MNIST example, we have two criteria: style and the number itself. An ideal model would learn to disentangle those concepts - it would have one number to encode the digit, and another number that somehow encodes the style. But modern machine learning entangles ideas across directions in the latent space. Our hope: by disentangling concepts, we could.
- Sim2Real: We can train agents/world models in sim with massive parallelism - but how do we transfer to the real world?
- Efficient IRL learning: Some work combines classical Langrangian mechanics with Reinforcement learning to learn effective locomotion policies with a few minutes of real-world experience.
