#import "@preview/touying:0.8.0": *
#import "/themes/personal.typ": slide-subtitle, title-slide
#import "/themes/supervision.typ": supervision-theme

#show: supervision-theme

// The master imports this content without the standalone show rule.
#let slides = [
  #title-slide(date: [2 December 2026])

  == Last Week
  #slide-subtitle[ROS2 Migration]
  TODOs from last meeting
  - ROS2 Migration
    - _Compliant controller ported to ROS2 and tested in teleop/RAMP_
    - _Controller-agnostic interface added so we can add new controllers in future_
    - _Still some tuning of Tesollos and RAMP to be done_
    - _Tesollo power draw issue_
  - Block stacking:
    - _Retooled my Dreamer impl for the MJLab environment and started training policies for basic 'reach' task_
    - Remaining work to be done on FoundationPose (Multi-Object, SAM3 speed, Frank Test, ROS2 interface)

  == Dreamer in Sim

  First test on Joe's reaching task: just tasked with getting the end-effectors to the dense_reward $r=|x_"ee" - x_"target"|^2$

  #image("assets/frank-ee-definitions.png", height: 80%)

  == Dreamer in Sim

  Learns a hacky policy - slamming its arms together and maxing out a lot of the joint torques. Mean reward $-13.3 plus.minus 3.2$ #only("2-3")[compared to Joe's CEM-MPC controller at $-6.7 plus.minus 0.7$]

  #only(1)[#image("assets/dec_2/eval.gif", width: 50%)]  
  #only(2)[#image("assets/dec_2/eval_mpc.gif", width: 50%)]  
  #only(3)[#image("assets/dec_2/wm_recon.gif", width: 80%)]  

  == TODOs

  Having done more reading, now seeing ways in which SuperMimic differs to Dreamer:
  - Open-loop control
  - Fully deterministic policy
  - Sim context
  - Velocity encoder projecting to shared latent space with mocap encoder - although they only report preliminary results and don't focus on it heavily
]
#slides
