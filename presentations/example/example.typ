// Faithful conversion of beamer_temp/src/presentation.tex in beamer.zip.
#import "@preview/touying:0.8.0": *
#import "/a2i.typ": a2i-theme, title-slide, focus-slide

#show: a2i-theme.with(
  font: sys.inputs.at("font", default: "Charter"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [Research Update],
    author: "Branton DeMoss",
    institution: [DPhil Student],
    date: [December 2021],
  ),
)

#title-slide()

== Policy Learning

#slide(setting: body => text(size: 19pt, body))[
  One approach to learning good robotic control policies is Reinforcement Learning (RL), which learns a policy that maximises future expected rewards. Limitations include:

  #grid(
    columns: (3fr, 2fr),
    gutter: 8mm,
    align: horizon,
    [
      + Rewards must be specifiable. Consider tasks like dancing, driving, or dextrous manipulation.
      + Not sample efficient, requiring many thousands or millions of trials to learn good policies.
      + Because of 2, it is difficult to get working in the real world, and has found most of its success in _simulable_ environments.
        - Training in simulation introduces the so-called sim2real problem.
    ],
    align(center)[
      #image("ballet.png", height: 47mm, alt: "Ballet dancer balancing on one foot")
      #v(3mm)
      #image("robot-sweeping.jpg", height: 40mm, alt: "Robot sweeping the floor")
    ],
  )
]

== Imitation Learning

#slide(setting: body => text(size: 18.5pt, body))[
  Imitation Learning (IL) is a set of learning techniques which use demonstration datasets to directly learn policies. Some flavours of IL include:

  - Behaviour Cloning\*
    - The most straightforward kind of IL, Behaviour Cloning treats policy learning as a supervised task where we directly approximate the demonstration policy: $hat(pi): s arrow a$
  - KL-Regularized Imitation
    - Maximize RL reward while minimizing divergence from a behavior policy.
    - $J(pi_theta) = sum_(s in S) d^pi (s) sum_(a in cal(A)) pi_theta (a mid(|) s) Q^pi (s, a) + op("KL")(tau mid(|) pi)$
    - Mixes online RL with behavior constraints from a demonstration dataset.
  - Offline RL#footnote[_Should I Run Offline Reinforcement Learning or Behavioral Cloning?_: ICLR 2022 Conference Blind Submission]
    - CQL - not exactly "imitation learning", but regularizes Q estimates outside of dataset support.
]

== Correcting Behaviour Cloning with Online Supervision

#slide(setting: body => text(size: 18.5pt, body))[
  - Behaviour Cloning (BC) has a distribution shift problem:
    - If there is some error $epsilon$ in the cloned policy, then for a decision sequence with length $T$, there are $O(T^2 epsilon)$ in the induced state distribution of the learner#footnote[Ross et al. _Efficient Reductions for Imitation Learning_. PMLR 2010.].
    - Intuitively, the BC agent has not seen _its own_ induced state distribution during training, and fails to recover when it is leaving the training data support.
    - In supervised learning, the model is a function of the data. In RL, the data is a function of the model. This mismatch causes naïve behaviour cloning to fail.
  - Correct this by letting the BC policy interact with the environment, and record human corrections when it starts to make mistakes.
    - This reduces the error to $O(T epsilon)$
  - This is the DAgger framework#footnote[Ross et al. _A Reduction of Imitation Learning and Structured Prediction to No-Regret Online Learning_. AISTATS 2011.]. It works, but suffers from the usual online real-world problems: expensive, potentially dangerous, and not very scalable.
]

== Proposal: Offline DAgger with World Models

#slide(setting: body => text(size: 20pt, body))[
  - Unroll BC policy in learned world model: BC agent will encounter _its own_ induced state distribution.
  - But how do we learn recovery actions? No online human-in-the-loop.
  - Solution: Only unroll from states in the offline dataset, and treat the _state divergence_ as cost for reinforcement learning.
    - $cal(L) = sum_(i=0)^T op("KL")(h(s_pi^i), h(s_(hat(pi))^i))$
  - *Key assumption*: the world model can generalize to small action deviations.
    - Postulate: World models ought to benefit from a _blessing_ of dimensionality via complex observation states - there should be very strong constraints on state transitions that generalize well.
  - The world model should be able to learn from _any_ behavior data.
]

== Limitations and Future Work

- The behavior is totally unconditional. How can we add goal conditioning to this framework?
- We assume the training data is sufficient to support small deviations in the cloned behavior policy. What about in environments where state is extremely sensitive to behavior deviations? E.g. multi-agent settings
- Evidence that there are environments for which planning at test time greatly improves behavior, even given superhuman policies (e.g. Go). Can we learn a useful value function without rewards (Inverse RL)?


// Reserve each status label's width so leaders remain on the question's last
// line even when a different font changes the wrapping.
#let progress-row(question, status) = grid(
  columns: (1fr, auto),
  column-gutter: 2mm,
  align: bottom,
  [#question #box(width: 1fr, repeat[.])],
  status,
)

== Current Status

#slide(setting: body => text(size: 19pt, body))[
  Many moving pieces, confirm each component working from inside out:

  - #progress-row([Does my policy-gradient implementation (A2C) work?], [#sym.checkmark])
  - #progress-row([Does my world model converge on a simple, state-based environment?], [#sym.checkmark])
  - #progress-row([Does behavior cloning converge on expert policy-gradient agent data?], [#sym.checkmark])
    - Actually BC doesn't seem to fail in cart pole. Clearly environment complexity is a factor in making this necessary...
  - #progress-row([Does an RL agent trained only in the world model converge and transfer to the real environment successfully?], [*In Progress*])
  - #progress-row([Does the state divergence trick in the world model work?], [Coming Soon#super[TM]])
]

#focus-slide(config: config-page(
  background: image("paintmines.jpg", width: 100%, height: 100%, fit: "cover", alt: "Closing slide photograph"),
))[Thank you!]
