#import "@preview/touying:0.8.0": *
#import "/themes/a2i.typ": a2i-theme, focus-slide, title-slide

// Presentation metadata uses Touying's config-info.
// For a portable font: font: "Libertinus Serif", or --input font="Libertinus Serif".
#show: a2i-theme.with(
  font: sys.inputs.at("font", default: "Charter"),
  config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
  config-info(
    title: [
      _Hallucinations in World Models are Predictable and Preventable_

      _by *N. Hansen* and *X. Wang*_
    ],
    author: "Alex Inch",
    institution: [],
    date: [October 2026],
  ),
)
#show image: align.with(center + bottom)
#title-slide(title-size: 24pt)

== The Problem

- In out-of-distribution states and actions, world models can hallucinate. /*Here talking about classic RL-type world*/
- Because these models are usually composed of multiple parts (encoder, decoder, dynamics), diagnosing the source of the failure, and the fix, is hard.
- If you derive a policy from your world model, hallucinations can lead to catastrophic failure.

#align(bottom + center)[
  #move(dy: 10mm)[#image("assets/robo-nutkick.png", width: 50%)]
]
// #align(bottom + center)[
//     #move(dy: 12mm)[#image("assets/shitty-horse.png", width: 45%)]
//   ]

== This Paper Does A Lot

- Releases a massive multitask RL pretraining dataset, _MMBench2_.
- Distinguishes between three types of failure in world models.
- Propose a set of metrics to identify world model hallucination.
- Use these metrics to argue that hallucination is a consequence of insufficient state coverage.
- Evaluates the impact of different techniques on their hallucination metrics, in the multitask offline RL setting, using a Dreamer 4-style model.

== Dreamer 4 Architecture

For reference:

#image("assets/dreamer-4.png", width: 50%)

== Dataset

- _MMBench2_: large dataset (427 hours\@15fps) of rollouts over 210 tasks from different settings, collected by a range of policies (single-task TDMPC2 agents, random policies, human play, etc...).
- Pretrain a Dreamer 4 model on 200 of the tasks, keeping 10 tasks back as unseen settings.
#image("assets/dataset-distribution.png", width: 80%)

== Flavours of Hallucination
#slide(composer: (60%, auto))[
  The authors identify three types of hallucination in world models.
  + The latent fails to encode the task-relevant structure of the input image.
  #pause
  + Action inputs are ignored.
  #pause
  + Failure to model world dynamics realistically
][
  #meanwhile

  #alternatives[
    #image("assets/decoder_fail.png")
  ][
    #image("assets/action_fail.png")
  ][
    #image("assets/dynamics_fail.png")
  ]
]
== The Metrics
// Annotated diagram shown once
#let annotated_coverage_diagram = block(width: 60%)[
  #set align(center)
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center + bottom,
    [Image], [State Coverage], [$u_r$],
    row-gutter: 0.2em,
    grid.cell(colspan: 3, image("assets/ur_3_single.png", width: 100%)),
  )
]

#let three_preds_diagram = block(width: 65%)[
  #image("assets/three-predictors.png", width: 100%)
]

They propose three metrics designed to capture hallucination (without needing ground truth)

+ Tokeniser round-trip residual #only((1, 2))[$ u_r = lr(||hat(z) - "Encode"("Decode"(hat(z)))||, size: #140%) $] #only(3)[$u_r$]
#only(1)[
  #align(bottom + center)[
    #move(dy: 15mm)[#annotated_coverage_diagram]
  ]
]

#only(2)[
  #align(bottom + center)[
    #move(dy: 5mm)[#image("assets/ur-all.png", width: 80%)]
  ]
]
#pause
#pause
+ Flow instability ($u_f$): how much the latent dynamics diffusion model prediction changes per Euler substep.
+ Inter-seed variance ($u_s$) across rollouts from the same starting point, as an estimate of epistemic uncertainty.
#only(3)[
  #align(bottom + center)[
    #move(dy: 12mm)[#three_preds_diagram]
  ]
]

== Evaluation Metrics

They also use ground-truth derived metrics
+ Action-shuffle ratio: the ratio of the MSE of a predicted latent rollout given true actions vs. batch-shuffled actions (_'if I totally change my action sequence, do the predicted latents change?'_)
+ PSNR: Peak signal-to-noise ratio as a measure of encoder/decoder faithfulness. (basically just proportional to log pixel MSE: $-log sum_i ||x_i - hat(x)_i||^2$)
+ Rollout PSNR gain: compares rollout encoder/decoder PSNR to a baseline of a single repeated frame, evaluated over a rollout.
+ Task performance (using MPC instead of training a policy like normal Dreamer)

== Result 1: Their metrics seem to track hallucination
#only(1)[
  Against the rollout PSNR gain all three proposed metrics have a Spearman's coefficient (measure of monotonicity) of about $rho = -0.8$.
  #image("assets/three-predictors.png", width: 80%)
]
#pause
#only(2)[
  And, using labels defined by the ground-truth metrics:
  - _Action ignored:_ action-shuffling ratio < 1.1
  - _Scene divergent:_ world model rollout PSNR is worse than just repeating the frame
  #image("assets/detecting-hallucination-table.png", width: 80%)
]
== Result 2: Sampling strategy can affect hallucation
Consider two tasks: A and B. Task B takes longer, so it takes up 80% of the replay buffer. We can sample:
- Per-frame _20:80_
- Per-task _50:50_ (or _'coverage-aware'_)

They show that, for fine-tuning, per-task sampling improves hallucination metrics (task performance #emoji.person.shrug)

#image("assets/coverage-aware-training.png", width: 55%)

== Result 3: $u_r$ can be used to drive exploration

Finetuning on data collected by a $u_r$-aware policy (i.e. using MPC to find high $u_r$ action sequences) leads to better task performance than generating that data with a random policy.
// TODO: gave this to Codex and it couldn't verify that they compute-match the 'All(combined)' row so hard to say what that tells you

#align(bottom + center)[#move(dy: 10mm)[#image("assets/finetuning-task.png", width: 70%)]]


== Result 4: Pretrained tokenisers generalise better, unless you finetune your one only
And now for something completely different... Use a large pretrained video tokeniser and see how it does on reconstruction only, for seen and unseen data. Big models generalise better.

#image("assets/off-the-shelf.png", width: 60%)

== What's Useful
- The framing around specific failure modes of world models seems valuable - could give angles for debugging what exactly is going wrong.
- Some tricks for multitask learning.
- Idea around using these metrics to drive exploration when learning a world model.
- Some of the ground-truth metrics (action-shuffling, maybe $Delta$PSNR) are worthwhile.
- Comes with a massive dataset that could be useful.

#focus-slide[Thanks!]

== Result 3: $u_r$ can be used to drive exploration
State-action coverage under $u_r$ is higher than expert policies.

#align(center + horizon)[
#move()[#image("assets/task-distribution.png", width: 90%)]
]

== Moans, Gripes and Nitpicks
#set text(size: 15pt)
- They use Dreamer 4 but evaluate it with MPC (without learning a terminal cost/value function). They don't clarify why they use Dreamer - maybe because it does pixel reconstruction?
- PSNR is a shabby metric - can just pick up on background detail.
- Their binary labels for 'action ignored' or 'scene diverged' are arbitrary thresholds. They don't identify perceptual failures.
- Their metrics don't inform the sampling intervention, and it's unclear whether per-task sampling boosts performance.
- Their metrics don't distinguish between the types of failure they identify in the framing. They revert to talking about state coverage.
- Don't compare how hard these are to compute. $u_f$ is basically free, $u_r$ requires encoding and decoding again, $u_s$ requires running N rollouts in parallel to compute the variance.
- For 'scene divergence' classification, their 'visual motion' baseline basically matches methods.
- Not a single error bar to be found.
- It's unclear whether $u_r$ is useful in data collection - the set of comparisons is quite murky. Is it better than any old intrinsic curiosity term? And is '_All(combined)_' compute-matched to the others? Codex couldn't figure it out from the repo.
- Their framing may miss other kinds of hallucination: lack of persistence/memory, reward hallucination, mode collapse when multiple state transitions are possible.

