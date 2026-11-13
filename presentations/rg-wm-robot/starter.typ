#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ": a2i-theme, focus-slide, slide-source, slide-subtitle, title-slide

#let appendix = sys.inputs.at("appendix", default: "true") == "true"

#show: a2i-theme.with(
  font: sys.inputs.at("font", default: "Charter"),
  auto-fit: false,
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [_World Models On Robots in The Real World_],
    author: "Alex Inch",
    institution: [],
    date: [13 November 2026],
  ),
)
#show image: align.with(center + bottom)

#let papers = (
  dreamerv3: (name: [Hafner et al., DreamerV3], url: "https://arxiv.org/pdf/2301.04104v1"),
  dd: (name: [Wu et al., DayDreamer], url: "https://proceedings.mlr.press/v205/wu23c/wu23c.pdf"),
  modem: (name: [Lancaster et al., MoDem-V2], url: "https://arxiv.org/pdf/2309.14236v2"),
  tactile: (name: [Palenicek et al., Learning Tactile Insertion], url: "https://arxiv.org/pdf/2405.00383v2"),
  sd: (name: [Levy et al., SimDist], url: "https://arxiv.org/pdf/2603.15759v2"),
  sky: (name: [Verraest et al., SkyDreamer], url: "https://arxiv.org/pdf/2510.14783v1"),
  fowm: (name: [Feng et al., FOWM], url: "https://arxiv.org/pdf/2310.16029v1"),
  rwm: (name: [Li et al., RWM], url: "https://arxiv.org/pdf/2501.10100v5"),
  rwmu: (name: [Li et al., RWM-U], url: "https://arxiv.org/pdf/2504.16680v3"),
  ssrl: (name: [Levy et al., SSRL], url: "https://arxiv.org/pdf/2410.09163v2"),
  sm: (name: [Liao et al., SuperMimic], url: "https://arxiv.org/pdf/2610.28480v1"),
  diwa: (name: [Chandra et al., DiWA], url: "https://proceedings.mlr.press/v305/chandra25a.html"),
  dmo: (name: [Amigo et al., DMO], url: "https://arxiv.org/html/2509.00215v2"),
  td: (name: [Hansen et al., TD-MPC], url: "https://proceedings.mlr.press/v162/hansen22a.html"),
  flex: (name: [Yan et al., Flex-π], url: "https://arxiv.org/html/2608.10860v3"),
  ctrl: (name: [Guo et al., Ctrl-World], url: "https://arxiv.org/abs/2510.10125v3"),
  omni: (name: [Yin et al., OmniReset], url: "https://arxiv.org/html/2603.15789v1#S3.SS3"),
)
#let source(key) = {
  let p = papers.at(key)
  slide-source(link(p.url, p.name))
}
#let sources(..keys) = {
  slide-source(
    keys
      .pos()
      .map(key => {
        let p = papers.at(key)
        link(p.url, p.name)
      })
      .join([; ]),
  )
}
#let evidence(file, height: 76mm, caption: none, alt: "Figure reproduced from the cited paper") = [
  #image("assets/" + file + ".png", width: 100%, height: height, fit: "contain", alt: alt)
  #if caption != none [
    #v(1mm)
    #text(size: 12pt, fill: rgb("67788d"), caption)
  ]
]

#title-slide(title-size: 38pt)

== Introduction
- Brief bit about world models (of course)
- How do we use a world model to control a robot (in the MBRL sense)
- World models + policies in the MBRL framing post-Dreamer
- Extensions to Dreamer which have been used in real-world robot deployments

== What's in a World Model?
#slide-subtitle[MBRL version]

// - *Sparse success:* a failed insertion gives little information about which earlier action went wrong.
// - *Hidden contact:* vision can miss slip, misalignment and force between parts or fingers.
// - *Coupled control:* two arms and dexterous hands change the contact geometry together.
// - *Long tasks:* grasping, alignment, insertion and recovery must work in sequence.
- Learn a world model $s' ~ f_theta (s, a)$ in interaction with the environment
- Get a policy out of the world model (RL in imagination or MPC)
- Deploy the policy, get new experience, improve the world model, repeat.

#image("assets/wm-loop.png", width: 35%)

#source("dd")

// == Why Do We Want World Models?
// - Real world data collection is slow and potentially dangerous, and RL is sample inefficient. World models can use the model to generate training data, cutting real-world data collection costs.
// - Testing how your policy reacts in dangerous scenarios in the real world is dangerous (obviously).
// - Interpreting a model-free RL policy is tough (world models can at least tell you what the agent _expects_ to happen?)


== Getting a Policy out of your World Model
#slide-subtitle[Training in imagination]
- Use your world model as a simulator which "imagines" experience.
- Do some kind of RL in imagination to learn a policy.
- Examples: _Dreamer, DayDreamer, SkyDreamer, SuperMimic_.
#image("assets/dreamer-arch.png", height: 75%)

#source("dreamerv3")

== Getting a Policy out of your World Model
#slide-subtitle[Planning during deployment]
- Generate a sequence of actions - roll them out in the world model, evaluate the results.
- Execute the first action, then replan.
- Examples: _TD-MPC, SimDist, MoDem-V2, FOWM_.
// #only(1)[#image("assets/tdmpc2-arch.png", height: 70%)]
#only(1)[#image("assets/tdmpc-mpc.png", height: 70%)]

#source("td")


== DayDreamer
#slide-subtitle[i.e. Dreamer on a robot]

Basically just takes Dreamer as-is and deploys it onto a robot.
- Trains a world model and policy online on real-world data.
- Big result: trains a simple quadruped locomotion policy in 1hr of real-world experience (with some heavy reward shaping)

#align[#image("assets/daydreamer.gif", width: 90%)]

#source("dd")


== DayDreamer
#slide-subtitle[How Does It Not Hurt Itself]

In sim your policy can blow itself up and you just reset. With a \$10,000 quadruped you better not.

They do a couple things to make it safer for real-world deployment:
- Hard limit joint ranges (so the policy doesn't self-collide)
- Low-pass filter joint commands to reduce motor wear
- Add a shell to the quadruped so it can fall over without damaging itself

#source("dd")

== DayDreamer
#slide-subtitle[Reward shaping]

One change they make to the original Dreamer paper is substantial reward shaping.

#only("1")[
  *UR5 pick and place*
  - Grasp: $+1$ from partial gripper closure.
  - Mistakenly drop in the same bin: $-1$.
  - Correctly place in the target bin: $+10$.
    - gripper auto opens over the target bin, which has sloped walls
]
#only("2-")[
  *Quadruped Locomotion*

  - $r^"upr" = 1/2(hat(z)^T [0, 0, 1] - 1)$
]
#only("3-")[- $r^"hip" = 1 - 1/4 |q^"hip" + 0.2|$]
#only("4-")[- $r^"shoulder" = 1 - 1/4 |q^"shoulder" + 0.2|$]
#only("5-")[- $r^"knee" = 1 - 1/4 |q^"knee" - 1.0|$]
#only("6-")[#v(0.5em)
  - $r^"velocity" = 5 (frac(max(0, hat(v)_x), ||hat(v)||_2) dot op("clip") (hat(v)_x / 0.3, -1, 1) + 1)$
]
#only("7-")[
  - $r = r^"upr" + II[r^"upr" > 0.7] r^"hip" + II[r^"hip" > 0.7]r^"shoul" + II[r^"shoul" > 0.7]r^"knee" + II[r^"knee" > 0.7]r^"velocity"$
]

#source("dd")


== DayDreamer

They use async learning to cut down on irl learning time:
- The actor is constantly collecting experience in the real world at 2-20Hz, pushing to a replay buffer
- In parallel, the world model trains on the replay buffer
- Also in parallel, the actor-critic trains in the world model
- The actor is occasionally pushed from the async setup to the robot policy

#image("assets/daydreamer-async.pdf")

#source("dd")

#focus-slide[Extensions: Privileged Information]

== Privileged Information: _SkyDreamer_
Quite a common addition: use "privileged" information as auxiliary losses. _SkyDreamer_ applies Dreamer via sim2real to drone-racing.
#only(1)[
  #image("assets/skydreamer-5-15.gif", width: 55%)
]
#only(2)[

  As well as predicting observations and reward, the world model has to predict:
  - Drone pose $(x, y, z, phi, theta, psi)$ in the global coordinate frame, and relative to the next gate
  - Velocity $(v_x, v_y, v_z, omega_x, omega_y, omega_z)$
  - Camera pose relative to the drone body
  - Simulator coefficients (like RPM limits, motor response)
    - These encourage system identification to try and smooth the sim2real transfer
]

// A lot of the extensions are about either improving sim2real or introducing task-specific knowledge to
// improve learning/performance

#source("sky")

== Privileged Information: Others
- _SimDist_ uses simulator state + domain randomisation parameters to train a data collection policy and critic in sim
- _SuperMimic_ receives domain randomisation state as context during training
- _Robotics World Model_ gets knee/foot/body contacts for quadrupeds and humanoids
#image("assets/simdist-privileged.png", height: 65%)

#sources("sd", "sm", "rwm")

#focus-slide[Extensions: Expert Demonstrations]

== Start with Expert Demonstrations: _MoDem-v2_

Deploying a pure RL policy to learn in the real world robot is dangerous. Even if you penalise torques, RL agents during exploration can exhibit unsafe behaviours. So what can we do to make that safer?

#only(1)[
  + Start with BC to skip the really bad exploration.
    - Given 10 expert demonstrations, train a BC policy
    - At the start of training use 100% BC-policy actions.
    - Over the course of training, anneal the BC usage to 0%, and transition towards 100% MPC-driven action selection.
  + Learn an policy and initialise MPC action trajectories around it, rather than fully random Gaussian proposals.
  + Ensemble critics and be pessimistic in the face of uncertainty:
  $ hat(r) = op("mean") (hat(r)_i) - w dot op("std")_i (hat(r)_i) $
]

#only(2)[#image("assets/modem-perf.png", width: 55%)]


#source("modem")

#focus-slide[Extensions: Switch Up The Learning Algorithm]

== Switch up the Learning Algorithm: _SSRL_

- Uses a pre-defined classical control model alongside a learned stochastic model to accelerate learning.
- Learns a walking policy in a few minutes of real-world interaction.


#only(1)[#image("assets/ssrl-arch.png", width: 80%)]
#only(2)[#image("assets/ssrl-walking.png", width: 80%)]

#source("ssrl")

== Switch up the Learning Algorithm: _SuperMimic_
- Learns to track humanoid joint trajectories, rather than learning to solve a task to maximise reward.
- Takes advantage of world model differentiability to learn using first-order gradients (instead of using the REINFORCE trick which underpins AC and PPO).
- Because the learning is proprioceptive and uses a cheap world model, they learn strong policies (with sim2real) in 3 hours on an H100.

#only(1)[#image("assets/super-mimic.gif", height: 50%)]
#only(2)[#image("assets/super-mimic-results.png", width: 80%)]
#source("sm")

== Aside - Analytic Policy Gradients vs. REINFORCE

In general in ML we want to estimate the gradients of some quantity via sampling - but in general
$
  nabla_theta EE[R] != EE[ nabla_theta R].
$

The usual fix is the _score function estimator_ - in RL this is often called the REINFORCE trick

$
  nabla_theta EE[R] & = sum_x nabla_theta p_theta (x) R \
                    & = sum_x p_theta (x) nabla_theta log p_theta (x) R
$

Using the fact that $nabla_theta p_theta = p_theta nabla_theta log p_theta$.


== Aside - Analytic Policy Gradients vs. REINFORCE

#[
  #set text(size: 16pt)

  Instead, we can try differentiating the gradient more directly.
  Our objective is

  $
    J(theta) = EE_(
      a_t ~ pi_theta(a | s_t),
      s_(t+1) ~ p(s_(t+1) | s_t, a_t)
    )[G],
  $

  #v(0.5em)
  for an undiscounted 2-step return
  $G = r(s_0, a_0) + r(s_1, a_1)$.
  Taking $s_0$ to be independent of $theta$, and using
  reparameterized samples, the total derivative is
  #v(0.5em)

  $
    (d G)/(d theta)
    &= (d r(s_0, a_0))/(d theta)
     + (d r(s_1, a_1))/(d theta) \
    &= (partial r(s_0, a_0))/(partial a_0)
       (d a_0)/(d theta) 
    + (partial r(s_1, a_1))/(partial s_1)
       (partial s_1)/(partial a_0)
       (d a_0)/(d theta) 
    + (partial r(s_1, a_1))/(partial a_1)
       (d a_1)/(d theta).
  $

We reparameterise the policy and transition as deterministic
functions of noise:
$a_t = g_theta (s_t, xi), s_(t+1) = f(s_t, a_t, xi)$
Collect all noise into $xi ~ q(xi)$, where $q$ is independent
of $theta$. A rollout's return is then $G(theta, xi)$, giving
$
  J(theta)
  = EE_(tau ~ p_theta)[G(tau)]
  = EE_(xi ~ q)[G(theta, xi)].
$

We can then move the gradient inside the expectation directly
$
  nabla_theta J(theta)
  = nabla_theta EE_(x ~ q)[G(theta, x)]
  = EE_(x ~ q)[nabla_theta G(theta, x)].
$]
== Switch up the Learning Algorithm: _RWM_

Where Dreamer uses analytic gradients or REINFORCE, _Robotic World Model_ aims to use PPO for policy learning. To make that work they need longer rollouts, so they also train the world model explicitly for coherent long-horizon generation (whereas Dreamer uses teacher forcing). Their PPO-trained policy deploys zero-shot from sim to real.

#only(1)[#image("assets/rwm-teacher-forcing.png", width: 75%)]
#only(2)[#image("assets/rwm-success.png", width: 90%)]

#source("rwm")

#focus-slide[Extensions: Mix Data Sources]

== Mix Data Sources: _RWM-U_

In order to extend the RWM method to learn from real-world data _as well as_ sim, they add:
- Training offline on a mix of simulated and real-world data
- Ensembles to estimate epistemic uncertainty and reward uncertainty (again):
$ tilde(r) = r - lambda op("Var", limits: #true)_i [ hat(mu)^((i))_(o_(t+1)) ] $

#only(1)[#image("assets/rwmu-training.png", width: 80%)]
#only(2)[#image("assets/rwmu-datamix.png", width: 80%)]

#source("rwmu")

// == Mix Data Sources: _FOWM_

// #only(1)[
//   - Train a TD-MPC world model on earlier robot runs.
//   - Keep learning on the robot, using equal amounts of old and new data.
//   - Penalise plans when the Q-functions disagree.

//   #evidence("fowm-overview", height: 76mm)
// ]

// #only(2)[
//   For picking with new distractors, success rises from *22% to 67%* after *20 new robot trials*.

//   - The model starts with 200 earlier picking runs.
//   - Hand-built detectors label grasps and successful lifts.

//   #evidence("fowm-pick-transfer", height: 60mm)
// ]

// #source("fowm")
== Mix Data Sources: _SimDist_

#only(1)[
  - Train an expert policy in simulation.
  - Collect 100k runs per manipulation task, including failures and recoveries.
  - Train the world model to predict future states, rewards and the expert's value estimates.

  #evidence("simdist-pretraining", height: 70mm)
]

#only(2)[
  - Use the model to choose actions with MPC.
  - Collect real runs. Update only the dynamics; keep the other networks fixed.
  - No new reward labels are needed: rewards and values were learned in simulation.

  #evidence("simdist-adaptation", height: 68mm)
]

#source("sd")

== Conclusion

When adapting MBRL to real robots there are a few different levers we can pull:
- Using privileged information to encourage learning
- Mixing in real data
- Offline learning or BC with pessimism in the face of uncertainty
- Constraints on the policy (e.g. joint ranges, filtering) to prevent unsafe actions
- sim2real techniques like domain randomisation

#focus-slide[Thanks!] 

