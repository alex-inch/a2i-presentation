# World models on robots: evidence notes

Reviewed 12 November 2026 for the A2I reading group. Companion to [comparison-matrix.md](comparison-matrix.md).

These notes distinguish the proposed mechanism, reported experimental evidence, and our interpretation for bimanual assembly. They cover the main methods, experiments, limitations, and relevant reward/implementation appendices of eleven local Zotero PDFs. References below use **PDF page numbers starting at 1**, not proceedings pagination. References and unrelated appendix experiments were not exhaustively audited. Public links specify versions where possible. No experiments were reproduced and implementation details were not generally verified against code.

## 1. DayDreamer

**Source:** Wu et al., CoRL 2022 / PMLR 2023. [Public PDF](https://proceedings.mlr.press/v205/wu23c/wu23c.pdf), [local copy](papers/daydreamer.pdf). Zotero `YW2ZVFBW`.

### Mechanism and contribution

The paper applies DreamerV2 to physical robots rather than proposing a new core RL algorithm. A recurrent state-space model encodes multimodal observations into discrete latent variables, reconstructs observations, predicts latent dynamics and rewards, and supports actor–critic training in imagination. Continuous-control experiments use reparameterization gradients; discrete-action experiments use REINFORCE. A critic supplies value beyond short imagined trajectories. During execution the policy conditions on the current inferred recurrent state, without evaluating many candidate plans (§2, pp. 3–4).

The main operational addition is asynchronous collection and learning. The actor sends 128-step segments to replay; policy weights synchronize every 20 seconds. Collection can therefore continue while the learner makes many updates. The appendix and main text give slightly different nominal imagination/RSSM settings, so a slide should use the architecture and short-horizon principle rather than claim a uniquely specified hyperparameter (§3 implementation, p. 4; App. D, p. 15).

### Rewards and environment engineering

- **UR5:** +1 for a grasp detected from partial gripper closure; −1 for dropping in the same bin; +10 for placing in the other bin. This is staged sparse reward with intermediate grasp credit, not only an episode-end completion bit (§3.2, p. 6).
- **xArm:** the same reward/action setup, with RGB-D and a soft object attached to the gripper by a string (§3.3, pp. 6–7).
- **A1:** dense sum of uprightness, hip/shoulder/knee standing-pose terms and forward velocity. Each successive term activates only after preceding terms reach at least 0.7. This prevents exploiting unreliable contact-dependent velocity estimates while lying down (§3.1, pp. 5–6).
- **Sphero:** negative distance to a fixed goal from a separate vision pipeline. The position estimate supplies reward, not policy input (§3.4, pp. 7–8; App. E).

The arm environment includes known bin positions, collision prevention, restricted vertical motion and automatic release over the destination. Slanted bins keep objects in the workspace. Quadruped actions are filtered, joint ranges restricted, and the robot is physically protected. “No resets” for the A1 does not mean no human involvement: the operator intervenes at the end of the available training area (§3.1; App. E, p. 15).

### Evidence and assembly interpretation

The A1 learns to roll over, stand and walk in about one hour. UR5 reaches about 2.5 objects/minute at eight hours; xArm about 3.1 at ten hours. Hardware baselines include SAC, Rainbow/PPO and DrQv2, depending on the task. A1's illustrated training curve is a single run; the experiments are not a broad multi-seed study (§3, pp. 5–8).

**Interpretation:** a good common-loop baseline. Its manipulation results establish sparse event-reward learning in an engineered pick/place setting. They leave open dexterous insertion, two-arm coordination, and the reward/collection infrastructure those tasks require.

## 2. SSRL: Learning to Walk from Three Minutes of Real-World Data

**Source:** Levy, Westenbroek & Fridovich-Keil, arXiv:2410.09163v2, 28 October 2024. [Public PDF](https://arxiv.org/pdf/2410.09163v2), [local copy](papers/ssrl.pdf). Zotero `L7BI3VJ7`.

### Mechanism and contribution

The known robot equation is

\[
M(q)\ddot q+C(q,\dot q)+G(q)=B\tau+\tau_e.
\]

The learned part approximates unknown generalized external forces, including contact and parasitic dissipation. It does not explicitly identify a contact point/Jacobian and force separately. A history encoder informs force estimates about unobserved environmental effects. An ensemble supplies force estimates and state-prediction noise; a known numerical integrator propagates the physical state. Models train with a multi-step prediction objective (§§1–3, pp. 2–5).

Policy optimization is MBPO/Dyna-like SAC using a mixture of real data and short synthetic rollouts branched from real trajectories. It does not backpropagate the task return through the model to update the actor. Real actions use the mean policy because injected noise produced erratic physical behavior; imagined exploration remains stochastic. Model-rollout length increases during training (§3.4, pp. 5–6).

### Rewards, sensing, and control assumptions

The dense reward combines forward velocity (weight 0.42), yaw-rate control (0.11), roll/pitch stability (0.05 each), yaw control (0.11), side-velocity control (0.11), vertical acceleration and roll/pitch-rate terms (0.03 each), energy (0.05), and excessive torque (0.02). Most non-speed terms are exponential functions. Falling terminates reward accumulation at roll or pitch beyond π/4. Rewards are computed from measured/predicted physical quantities, not a separately learned scalar reward (§2; App. A.2, pp. 13–14).

The experiment uses Vicon for linear velocity, along with IMU and joint encoders. The model assumes known mechanical parameters and enough observable state to propagate the equations. The nine policy outputs change a nominal gait's foot positions and height; IK then produces joint targets for PD control. This control structure is a significant prior (§4.1, p. 6; App. A, pp. 13–14).

### Evidence and assembly interpretation

Each real experiment uses 18 epochs × 1,000 steps at 100 Hz = 18,000 steps = three minutes of **interaction**. Training alternates with collection; this is not an end-to-end three-minute wall-clock claim. Reported speeds are 0.98 m/s on hard ground and 0.53 m/s on memory foam. Models, actor and critic reset at 10k steps to improve plasticity (§4.1, p. 6).

Simulation ablations compare structured versus black-box dynamics and one-step versus four-step training losses, with four seeds. Structure and multi-step training improve prediction and policy performance in those tests (§4.2, pp. 6–7). The paper explicitly notes that proprioception alone cannot anticipate changing terrain/obstacles (§6, p. 8).

**Interpretation:** it motivates known-dynamics plus learned-contact models for manipulation. Its data budget cannot be transferred to assembly without addressing object state, contact observability, and the structured controller.

## 3. SimDist: Simulation Distillation

**Source:** Levy et al., arXiv:2603.15759v2, 12 May 2026 / RSS 2026. [Public PDF](https://arxiv.org/pdf/2603.15759v2), [local copy](papers/simdist.pdf). Zotero `LWYYZSVD`.

### Mechanism and contribution

SimDist splits sim-to-real adaptation into a task-structure component and a dynamics component. First train an expert and value function from privileged simulator state. Generate broad data using experts, suboptimal checkpoints and temporally contiguous action perturbations. Distill an encoder, history model, latent dynamics, reward/value predictors and a BC proposal. The learned state is task-oriented and has no pixel reconstruction objective (§IV-A, pp. 4–5).

At deployment, MPPI evaluates latent plans using predicted rewards and a terminal value. Real adaptation minimizes multi-step latent prediction error while **freezing the encoder, history encoder, reward model, value model and base policy**. The +BC variant additionally updates the base policy from 20 demonstrations. This is more specific than “finetune a world model”: the separation of fixed evaluators and adaptable transitions is the main proposal (§IV-B, Algorithm 1, p. 5).

To make planning practical, the history uses proprioception/action history and only the latest high-dimensional observation. A transformer predicts an entire future latent chunk in parallel with a causal mask. Sequence-to-sequence reward/value heads evaluate trajectory structure (§IV-C, p. 6).

### Reward supervision and its transfer

Rewards and expert value labels are generated from simulator state. Real dynamics adaptation uses observations and actions without real reward labels. This removes real reward measurement from that update, while retaining a task objective supplied in simulation (§§III–IV, pp. 4–5).

Manipulation rewards are delegated to reference [53], **OmniReset**. Its public §3.3 defines a common sum of task-completion, object-to-goal distance, gripper-to-object proximity, smoothness and unsafe-state termination terms. Thus the supervision is **dense**, even though components/weights are shared across tasks. Exact SimDist task coefficients and code equivalence remain unchecked. [OmniReset reward description](https://arxiv.org/html/2603.15789v1#S3.SS3).

For quadrupeds, App. C Table V lists velocity/yaw tracking and gait rewards with penalties on vertical/rotational motion, orientation, hip deviation, torque, acceleration and action rate. These are learned by the frozen reward model from simulated labels (pp. 13–14).

### Data, evidence, and qualifications

- **Manipulation:** UR5e, three RGB cameras plus joints, relative end-effector pose and gripper actions at 5 Hz. History and prediction horizons are five steps, about one second. Simulation generates 100k trajectories per task. Real experiments compare roughly 100–120 episodes of adaptation. Tasks are picking/alignment/insertion of a square peg and picking/alignment/threading of a table leg (§V, pp. 6–8; App. B, p. 13).
- **Locomotion:** about 100M generated simulator transitions, following about 490M steps for expert training. Model pretraining takes about 28 GPU hours in the specified setup. Final real results use 32.1 minutes Foam and 35.7 minutes Slippery Slope, each evaluated at three speeds with five trials per speed (App. C, pp. 14–16). The introductory summary says **15–30 minutes** (p. 3). Keep the headline and detailed budgets in their own contexts.
- **Modularity:** unfreezing the encoder collapses performance in Fig. 10; unfreezing value performs poorly. These real adaptation curves support the freezing decision (pp. 8–9).
- **Data/design ablations:** Table I is **simulation**, not hardware. Full versus expert-only data gives peg success 0.90 versus 0.10 and table-leg success 0.85 versus 0.05. Adding observation reconstruction reduces manipulation success to 0.32 and 0.21 while slightly improving quadruped return (p. 9, visually checked).

The baselines are not uniformly supervision-matched: some manipulation baselines get sparse real rewards, some use transferred values, and BC baselines get 100 real demonstrations. Locomotion baselines share the learned reward model. These comparisons evaluate complete systems and do not isolate one architecture change (§V-B, pp. 6–7). Frozen reward/value heads may cap improvements, and simulator coverage remains necessary (§VI, p. 9).

**Interpretation:** probably the strongest central assembly example. It turns the question into which parts of task understanding transfer and which need correction from real contact dynamics. It does not establish tactile, dexterous-hand or bimanual transfer.

## 4. Robotic World Model (RWM)

**Source:** Li, Krause & Hutter, arXiv:2501.10100v5, 14 December 2025. [Public PDF](https://arxiv.org/pdf/2501.10100v5), [local copy](papers/rwm.pdf). Zotero `6MWULZQQ`.

### Mechanism

RWM uses a GRU over historical observations/actions and predicts Gaussian next-observation distributions. “Dual autoregression” refers to processing historical context recurrently and feeding predicted future observations back into subsequent forecast steps. Training minimizes multi-step errors on observations and auxiliary privileged quantities (§3.2, pp. 4–5).

In MBPO-PPO, imagined agents start from replay histories, roll out model-predicted observations and specified rewards, and train an actor using PPO. This does not require differentiating policy returns through the dynamics. The reported configuration uses 32 history steps, eight training forecast steps and 100 imagination steps at 50 Hz. One hundred model steps here is about two seconds, not evidence of long multi-stage task reasoning (§§3–4; App. A.3, pp. 18–19).

### Rewards and privileged targets

The reward is computed from predicted physical observations and predicted privileged information. It includes linear/yaw velocity tracking, vertical/roll/pitch velocity penalties, torques, joint acceleration, action-rate changes, air time, undesired contacts, orientation and platform-specific clearance/deviation terms. App. A.1 supplies equations and weights (pp. 14–16).

Privileged prediction targets include knee/foot contacts for ANYmal and body contacts, foot heights/velocities for G1. Predicted failures terminate imagined episodes. This matters: the paper's phrase about lacking domain-specific architectural biases does not mean the full learning system lacks privileged supervision or engineered rewards (§3; App. A.1/A.4.3).

### What actually happens on hardware

The policy/model online learning loop runs in a **single shifted simulator**, followed by zero-shot actor transfer to ANYmal D and G1. The paper explicitly states that directly performing the policy-training phase on hardware remains future work because of collisions, reset requirements and missing privileged measurements (App. A.4.4, p. 20).

Table 1 reports a 6M-transition model pretraining comparison, 50 minutes model pretraining plus five minutes policy optimization, versus ten minutes PPO in a high-fidelity simulator. Its real tracking scores are essentially matched (0.90 ± 0.04 versus 0.90 ± 0.03), so it is not a universal training-speed win (§5, p. 9).

Architectural comparisons need care: the main baselines often use teacher forcing. The paper says an RSSM trained with the proposed autoregressive procedure achieves comparable performance; it chooses the GRU for simplicity and efficiency (§4.3, p. 8). Simulation prediction comparisons cover several manipulation systems and Allegro reposing, while physical deployment focuses on locomotion.

**Interpretation:** useful for multi-step training, contact-state prediction and exposing model exploitation. Do not present it as a demonstration of online model learning on a physical assembly robot.

## 5. Uncertainty-Aware RWM (RWM-U)

**Source:** Li, Krause & Hutter, arXiv:2504.16680v3, 8 January 2026. [Public PDF](https://arxiv.org/pdf/2504.16680v3), [local copy](papers/rwm-u.pdf). Zotero `XCTCA5UK`.

### Change relative to RWM

RWM-U adds bootstrapped prediction heads after a shared recurrent extractor. Each predicts Gaussian means/variances. Spread among predicted means estimates epistemic uncertainty; within-head variance captures aleatoric uncertainty. During the reported mean-prediction rollout, the disagreement signal identifies unreliable model regions (§4.1, pp. 4–5).

MOPO-PPO uses

\[
\tilde r_t=r_t-\lambda u_t
\]

to discourage exploitation of uncertain imagined transitions. With the model fitted on a fixed dataset, PPO generates current-policy rollouts inside that model. **The external-data regime is entirely offline despite PPO being on-policy in imagination** (§4.2, pp. 5–6). A conceptual comparison with FOWM should distinguish dynamics-prediction disagreement here from Q-value disagreement there.

### Rewards, data and privileged quantities

The task reward remains the explicitly specified dense locomotion objective; uncertainty adds a penalty rather than discovers the task. Auxiliary privileged quantities and reward definitions are documented in App. A.1 (pp. 14–16). The paper does not fully spell out how all auxiliary simulator-only labels are handled for every real-data mixture. It is unsafe to infer that arbitrary unlabelled real logs can reproduce the complete training recipe without that work.

The strongest reported ANYmal mixture is 800k simulator + 200k real transitions, giving normalized real score 0.91 ± 0.03, versus 0.79 ± 0.02 for the collector and 0.88 ± 0.01 for an online model-free simulator comparator. Increasing real transitions at fixed total dataset size degrades performance in their study; the authors attribute this to less diverse safe real trajectories (Table 1, p. 10).

App. A.4 describes about one hour / 200k real transitions gathered using a previously trained velocity policy, odometry/LiDAR-based bounds, fallback commands and joystick override. Separately, Table S10 gives a 6M-transition model-training configuration; it should not replace the task-specific one-million-total mixture in Table 1 (pp. 17–18).

### Evidence and boundaries

The paper tests uncertainty strength, dataset type and offline baselines; physical deployment covers ANYmal and G1. Franka reaching is a simulation comparison. Too little uncertainty penalty produces model exploitation; too much produces stationary/conservative policies. λ needs calibration (§5, pp. 6–10).

**Interpretation:** directly relevant to the risk of optimizing assembly policies against unsupported model predictions. It demonstrates offline learning from previously gathered experience, not zero real data or automatic dataset coverage.

## 6. SuperMimic

**Source:** Liao et al., local arXiv:2610.28480v1, 20 October 2026. [Reviewed local-version PDF](https://arxiv.org/pdf/2610.28480v1), [local copy](papers/supermimic.pdf). Zotero `SU5S4XZI`. Public [v2, 9 November 2026](https://arxiv.org/pdf/2610.28480v2) was also checked for the central mechanism and scope limitations; detailed page references below are to the local v1.

### Mechanism and differences from Dreamer

The main loop alternates collecting transitions in MuJoCo Warp, fitting a neural dynamics model on eight-step autoregressive replay windows, and updating a goal-conditioned policy by backpropagation through 32 imagined steps plus critic bootstrapping. The model is frozen only during the actor backward pass, not permanently (§3, pp. 4–6).

The important differences include explicit simulator state rather than a visually inferred stochastic latent world, a deterministic model conditioned on known randomization context, separate sensor noise added to actor observations, and a dense reference-motion task. Policy goals include a sequence of future reference frames. A differentiable model by itself is not unique to SuperMimic: DayDreamer also uses pathwise gradients for its continuous tasks. Its contribution concerns the complete scalable humanoid training design and supporting experiments (§§2–3; App. A/C, pp. 13–15).

The model and critic can use privileged full state and episode context such as friction, calibration offsets and torso centre of mass. The deployed actor uses a ten-frame noisy proprioceptive history plus the selected goal interface. Thus “using proprioception” alone does not explain the claimed improvement.

### Reward and training priors

The dense tracking reward follows BeyondMimic: body position, orientation, linear/angular velocity, root pose, action smoothness and joint-limit regularization. Self-collision penalty is removed and joint-limit penalty reduced. Episode termination checks root-height/tilt deviation from the reference. A smooth survival weight in imagination makes termination differentiable (p. 5; App. A, pp. 13–14).

Motion data are filtered to remove terrain/object interaction and infeasible retargeting, leaving 129,514 clips / about 264.56 hours. Reset sampling emphasizes difficult motion segments. These reference trajectories, dense rewards, known simulator context and frequent simulator resets are substantial sources of structure (App. D–F, pp. 15–18).

### Evidence and interpretation

Three hours on one H100 exceeds the released SONIC checkpoint's return, compared with SONIC's reported seven days on 128 L40s. The paper discusses the different GPU types and motion dataset sizes. It reports 25 versus 179 failed motions on the filtered **training-set** motion benchmark, and zero after 9.8 hours on two GPUs. Those are not held-out physical-motion success counts (§4.1, p. 6; App. F, pp. 17–18).

More diagnostic experiments compare PPO on the same neural model: analytic updates reach its best return using about 64× fewer imagined steps in the selected motion experiment. The learned model is more than 10× faster than the simulator over practical batch sizes. Critic ablations examine horizon length and recovery (§§4.1–4.3, pp. 6–8).

Hardware results show four representative G1 motions. Dynamics training uses simulator transitions only, and the limitations explicitly exclude terrain/object interaction (§§4.4/6, pp. 8–9).

**Interpretation:** use it to examine training compute, gradient estimators and privileged model context. Its results leave the external-object dynamics central to assembly untested.

## 7. SkyDreamer

**Source:** Verraest et al., arXiv:2510.14783v1, 16 October 2025. [Public PDF](https://arxiv.org/pdf/2510.14783v1), [local copy](papers/skydreamer.pdf). Zotero `L55PFUK5`.

### Privileged information as a learning target

SkyDreamer builds on Informed Dreamer/DreamerV3. The encoder sees deployable observations, but the decoder reconstructs simulator-only state/parameter information: pose, velocity, camera extrinsics and dynamics parameters. It omits reconstructing segmentation images. This encourages recurrent latent state to preserve physical information and allows inspecting the inferred quantities (§II-B/G, pp. 4, 6–8).

The deployed input includes a 64×64 gate mask, measured body rates/RPMs and a known track-plan vector. The actor outputs four direct motor commands at 90 Hz. It does not run MPC. Decoded gate-relative state updates the flight-plan index, so decoded quantities have a functional role beyond visualization. Ground-truth state is unavailable during execution and is inferred from observation history (§II-H, pp. 8–9).

### Rewards and further additions

The task reward is

\[
r_t=5r_{\mathrm{progress}}-r_{\mathrm{rate}}+30r_{\mathrm{gate}}.
\]

Progress is reduction in distance to the next gate, gate passage gets a centre-weighted bonus, and angular rate is penalized. Virtual pre/post gates shape collision volumes. A reward head predicts these simulator rewards in imagination. There is no explicit “look at the gate” reward, but there remains substantial progress/geometry shaping (§II-C, p. 5).

The policy objective also penalizes changes in **mean** action, allowing exploration variance while reducing bang-bang motor control. Actor learning uses REINFORCE and 16 imagined steps, about 0.18 seconds, with a critic (§II-G, p. 8). Other ingredients include dynamics randomization, segmentation, calibrated camera intrinsics, GAN-based mask corruption, erosion/rolling-shutter effects, sensor delay treatment and deployment conversion to optimized onboard inference (pp. 6–10).

### Evidence and qualifications

Small-track policies train for 17M simulator steps / about 50 hours on the specified A100 partition; a large-track model uses 35M. Separate real imagery trains the segmentation and mask-transfer pipelines. This is simulator-to-hardware policy transfer with real perception-data engineering, not RL learning from real flights (§III, pp. 9–14).

Small-track results report 75 laps across 15 flights. Table IV also notes an excluded aborted flight before a progress-trigger fix and a background object covered to avoid a segmentation false positive (p. 13). State/parameter plots and real flights support the overall system, but no controlled ablation isolating privileged decoding from the other additions was located. State estimates can drift and false positives remain a limitation (p. 15).

**Interpretation:** a strong concrete example of simulator state/parameter supervision with sensor-only recurrent execution. It suggests assembly labels such as relative part pose or contact mode, but their observability and practical benefit must be tested.

## 8. MoDem-V2

**Source:** Lancaster et al., arXiv:2309.14236v2, 12 May 2024. [Public PDF](https://arxiv.org/pdf/2309.14236v2), [local copy](papers/modem-v2.pdf). Zotero `8IWWF5F2`.

### Mechanism and additions

MoDem supplies a TD-MPC-style decoder-free latent model, learned reward, actor proposals and terminal Q values, initialized with demonstrations. MoDem-V2 adds policy-centred action sampling, a schedule transferring control from BC to MPC, and actor/critic ensembles for pessimistic return estimates. Its planner combines mean ensemble return with a negatively weighted standard deviation (§§II/IV, pp. 3–4).

The central empirical problem is that the original planner immediately proposes actions far outside its demonstrations and exploits optimistic estimates, triggering hardware faults. Demonstration centring and staged handover aim to permit improvement while limiting that early exploration. These are action-selection and value-estimation changes rather than an entirely new dynamics architecture.

### Sparse reward is accompanied by task-specific detection

App. IX-B (p. 9) gives the actual mechanisms:

- **Pushing:** +1 while colour-thresholded overlap indicates the object covers the target region. Retractor reels or gravity reset the object.
- **Bin picking:** compare images before/after opening above the bin at episode end. On detected success, label earlier elevated portions of the trajectory +1 using a height threshold. A scripted policy supplies demonstrations and resets.
- **In-hand reorientation:** use top-down depth at the end to detect an upright bottle. Retrospectively label eligible elevated/open-hand states +1. Scripted actions supply demonstrations and knock over/recentre the bottle for resets.

Thus these are binary/event rewards, with some retrospective temporal labeling, rather than a generic success oracle available for arbitrary objects. D’Manus has ten controlled hand joints, but tactile sensor input is not part of the observation description. Do not infer tactile use from the hand hardware.

### Evidence and boundaries

All tasks use a Franka Panda at 12.5 Hz with RGB/proprioceptive input. The reorientation task adds the hand joints to the action space. There are ten demonstrations; initial BC seeding is 5,000 steps or 7,500 for reorientation. Fig. 6 labels best-policy results at eight minutes for pushing, 140 minutes for picking and 70 minutes for reorientation. Keep those figures rather than reducing every result to the discussion's “hour or less” wording. The exact inclusion of all demonstration collection/seeding/reset overhead in each displayed time is not fully specified (§VI; App. IX-E, p. 10).

Evaluations aggregate 30 trials. Strong component ablations and torque-penalty comparisons are in simulation; the original MoDem faults so frequently that a complete physical comparison is impractical (§VI, pp. 5–6). The paper assumes resettable, relatively narrow task initial states. Reported Fig. 6 performance is the best checkpoint achieved, not necessarily the final one.

**Interpretation:** among the strongest examples here for sparse-reward real manipulation and a dexterous hand. It motivates demonstrator-centred exploration, but does not demonstrate bimanual assembly, general tactile control, or unrestricted safe exploration.

## 9. FOWM: Finetuning Offline World Models in the Real World

**Source:** Feng et al., arXiv:2310.16029v1, 24 October 2023. [Public PDF](https://arxiv.org/pdf/2310.16029v1), [local copy](papers/fowm.pdf). Zotero `MPCW3G97`.

### Mechanism

The method extends TD-MPC for offline-to-online learning. It adds in-sample value learning via expectile regression, an advantage-weighted policy guide, five Q-functions as a lightweight epistemic proxy, and balanced offline/online minibatches. The dynamics and return models continue to adapt from new real rollouts (§3, pp. 3–5).

The planner's score is approximately

\[
\hat R=\sum_{t=0}^{H-1}\gamma^t(\hat r_t-\lambda u_t)
+\gamma^H(\hat Q_H-\lambda u_H),\qquad
u_t=\mathrm{Std}_i Q_i(z_t,a_t).
\]

This is Q-value disagreement, not an ensemble of dynamics predictions. The penalty acts during action search and can be changed without retraining the model. As new data reduce uncertainty, planning can become less restrictive (§3.2, pp. 4–5; App. C, p. 19).

### Reward, data and hardware

The real xArm7 receives RGB plus an eight-dimensional proprioceptive representation; kitchen uses two views. A restricted workspace limits exploration. Manually designed detectors supply reaching 0/1, picking 0/0.5/1, and kitchen 0/0.5/1 rewards, with intermediate grasp credit (App. B.1, pp. 16–17).

Offline data contain 120 reaching, 200 picking and 216 kitchen trajectories, followed by at most 20 online finetuning trials. These are not twenty-trial learning-from-scratch results. The reaching dataset combines 100 BC trajectories with 20 exploratory ones; descriptions differ between the main ablation and appendix regarding the latter's collection source, so the safe summary is “additional exploratory data” (§4, pp. 6–7; App. B.1).

### Evidence and boundaries

After 20 trials the base picking task reaches 50 ± 6% and kitchen 78 ± 0%. On picking with distractors, the method goes from 22 ± 11% to 67 ± 11%. A change of the target object's colour/shape fails to improve from zero. Results use two seeds and evaluation sets of 18 trials; transfer is local and depends on data quality (Tables 1–2, p. 5).

The controlled algorithm-component ablations are principally D4RL simulation experiments. There is a real data-diversity ablation for reaching: adding relatively few exploratory trajectories changes zero-shot capability substantially. The paper does not establish dexterous, tactile, or bimanual control (§4.1, p. 7).

**Interpretation:** a useful prototype for finetuning a manipulation world model from existing logs. The assembly questions are whether the data include recovery/contact transitions and whether the success detector gives any useful signal under a changed task.

## 10. Learning Tactile Insertion in the Real World

**Source:** Palenicek et al., arXiv:2405.00383v2, 31 July 2024. [Public PDF](https://arxiv.org/pdf/2405.00383v2), [local copy](papers/tactile-insertion.pdf). Zotero `VQHAC3QS`.

### Mechanism and physical setup

This short preliminary study uses DreamerV3 on a Franka Research 3. Input is one 64×64 GelSight Mini RGB image plus end-effector position, without a scene camera. The recurrent model is a natural fit for partial observation of contact. The policy issues relative Cartesian position targets at 20 Hz, through a motion generator and impedance controller (§II, p. 2).

The experiment is a **pregrasped** circular-peg insertion near a fixed hole. It does not learn the whole pick/assemble process. A string keeps a dropped peg attached; a reset box permits automatic regrasping. Workspace restrictions constrain exploration. Physical hole position stays fixed, while a per-episode offset up to 5 mm is added to reported end-effector position (§II).

### Reward and notation uncertainty

Table I describes a four-part reward: dense proximity to the goal, +100 goal bonus, −100 leaving-workspace penalty, and an action term. It is not sparse-reward insertion.

Visual inspection confirms two ambiguities in the printed table: the action term is positive despite being described as a penalty, and the success indicator is evaluated on `p_g` although that symbol also defines the goal region. Therefore the table should not be copied into a slide as a verified implementation. OptiTrack is described as evaluation-only; exact success detection and how reward calculation relates to true versus perturbed coordinates are insufficiently documented in this three-page report. Code verification or author clarification would be needed for reproduction.

### Evidence and interpretation

Simulation compares position+tactile, position-only and tactile-only; tactile improves learning. Real hardware compares position-only with position+tactile, with weaker early separation and a later benefit. Fig. 2, visually checked, extends to about 1.6M real environment steps. No exact end-to-end elapsed training time or seed/error-bar account is supplied. The authors explicitly call the results preliminary and suggest real gripper compliance may explain a simulation/reality difference (§III, p. 2).

Real and simulated learners train **separately from scratch**. The digital twin/Taxim experiment is not evidence of a tactile world model transferred from simulation.

**Interpretation:** useful evidence that an RSSM-based policy can exploit touch in a contact task, and a particularly good example of collection/reset infrastructure. It leaves sparse reward, visual-tactile fusion, dexterous fingers, varying parts, and bimanual assembly open.

## 11. DiWA: Diffusion Policy Adaptation with World Models

**Source:** Chandra et al., CoRL 2025 / PMLR 305:3378–3400. [Proceedings page](https://proceedings.mlr.press/v305/chandra25a.html), [local copy](papers/diwa.pdf). Zotero `AM7PSYYM`.

### Mechanism

A task-agnostic DreamerV2-style recurrent model is trained from unlabelled play, with separate static/wrist image encoders. It is then frozen. Per-skill demonstrations train a diffusion policy conditioned on its latents and a task-success classifier. PPO finetunes the diffusion policy in a combined MDP containing the internal denoising steps and imagined environment transitions (§4, pp. 4–6; App. S.1, pp. 14–18).

The main policy uses 20 denoising steps and predicts/executes four actions per chunk. It is a diffusion **action policy using a compact recurrent world model**, not a video diffusion world model or a jointly trained world-action model. It makes a useful bridge into the talk's later generative section.

### Reward supervision and model exploitation

Successful expert frames are manually annotated as positive examples. The classifier outputs

\[
\hat r_t=C_\psi(z_{t+1})\in[0,1].
\]

This produces a soft success-probability reward at every imagined transition. It needs labelled success examples even though world-model play data are unlabelled. Negative training frames are sampled from 15% of remaining frames. Validation on CALVIN gives mean latent-classifier precision/recall 0.89/0.98, versus 0.41/0.98 for a visual ResNet classifier (App. S.1.3, p. 16).

BC regularization is intended to keep policy updates near the pretrained policy. Without it, high imagined success can fail to transfer; too much suppresses improvement (App. S.4.2, p. 20). The paper's displayed regularization expression is not audited here as executable code; its stated purpose and ablation are the reliable comparison points.

### Privileged information, data and evidence

The main hardware-compatible model uses visual inputs. Simulation also compares a hybrid model with scene-state supervision and a variant that decodes scene state for analytical rewards. These improve finetuning, providing a within-paper example connecting privileged state representation and reward accuracy (§5.1, pp. 7–8).

The real Panda experiments use four hours of teleoperated play, reported as about 450k recorded transitions, plus 50 demonstrations for each of three cabinet/drawer skills. App. S.2.2 downsamples recordings from 30 Hz to 7.5 Hz for model training; do not label 450k as the post-downsampling transition count without checking. Real policies refine for about two million imagined steps (§5.2, p. 8; App. S.2, p. 18).

Fig. 4b, visually checked, shows approximate improvements from 45% to 78% for opening, 47% to 72% for closing, and 35% to 58% for sliding. These are graph readings rather than exact tabulated values. Evaluations use 20 rollouts/skill and three seeds, with fixed starts/configurations (p. 8).

There is no new physical training interaction during finetuning, but checkpoints are physically evaluated and the model already consumes substantial real data. The CALVIN results concern individual skills, not long task chains. Model errors persist while frozen; the limitations acknowledge that imagination improvements need physical validation (§7, p. 9).

**Interpretation:** strong evidence for using learned real-data dynamics to improve an existing demonstration policy and learn a reward surrogate. It leaves bimanual coordination and long assembly sequencing untested.

## 12. Resolving the forward/backward note

The draft's description likely refers to **DMO: First Order Model-Based RL through Decoupled Backpropagation**, Amigo et al., CoRL 2025. [Primary paper](https://arxiv.org/html/2509.00215v2). Its method and limitations were checked as an additional reference, outside the eleven-paper matrix.

DMO uses simulator trajectories for the forward pass and critic targets, with a learned differentiable model supplying backward derivatives along those trajectories. SuperMimic instead rolls the learned model forward during actor training. DMO demonstrates Go2 deployment and notes a dependence on differentiable rewards. A small state-vector MLP supplies its surrogate, limiting the demonstrated input scope. This is a useful comparison for the talk's gradient discussion, but it has not received the same complete evidence-note treatment as the core set.

## Questions and claims to carry into the deck

These are **our synthesis**, with supporting papers above, rather than claims any one author proves universally.

1. **A world model does not supply the task objective automatically.** The systems move supervision into robot events, demonstrations, simulator rewards/values, reference motions, or labelled success frames. For assembly, the question is which source we can obtain reliably.
2. **Model exploitation is a repeated practical problem.** Responses include conservative proposals and staged handover (MoDem-V2), pessimistic planning (FOWM), uncertainty-penalized policy learning (RWM-U), and BC regularization (DiWA). These use different uncertainty/constraint mechanisms and should not be conflated.
3. **Training-time and deployment-time model use differ.** SimDist/MoDem-V2/FOWM need online planning. DayDreamer/SkyDreamer/DiWA need online state inference but not a candidate-trajectory search. RWM/SuperMimic deploy actors trained using models.
4. **Privileged supervision is promising when the deployed sensors can infer what matters.** Contact labels, poses and dynamics parameters could improve assembly representation learning. That is a hypothesis for testing, especially under occlusion and multi-contact ambiguity.
5. **Long-horizon has multiple meanings.** Distinguish stable predictive rollout, credit beyond short imagination via a critic, temporal state inference, and selecting/composing stages of a long task. The papers address different subsets.
6. **Reset and reward infrastructure are part of the contribution.** Strings, bins, cameras, geometric thresholds and scripted resets make repeated learning possible. An assembly plan needs equally explicit recovery and data-collection provisions.

## Remaining verification work

- SimDist: exact manipulation reward coefficients and implementation equivalence to the cited OmniReset version; allocation of reset/training overhead to reported time budgets.
- RWM-U: handling of missing simulator-only auxiliary labels for each real-data mixture, and which model-training configuration corresponds to each reported experiment.
- SuperMimic: a complete v1→v2 change audit before quoting appendix-specific numbers in final slides. Core method and simulator/object-interaction limitations were checked in v2.
- Tactile insertion: printed reward notation/sign, success measurement, true/perturbed-coordinate use, and training-time/seed reporting.
- DiWA: deployed timing, exact recorded-versus-downsampled counts, and executable interpretation of BC regularization. Approximate graph values should remain marked approximate.
- The candidate TD-MPC peg-insertion paper mentioned in the original draft is not uniquely identified. SimDist provides a verified MPC-based assembly example; FOWM and MoDem-V2 cover other real manipulation tasks.

WAM/video-generative papers have intentionally not yet been given core-method rows. Their comparison should include action conditioning, whether generated futures participate at execution, supervision sources, and closed-loop physical evidence.
