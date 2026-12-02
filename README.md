# Brownian motion of suspended particles

SIOG 223A Final Project 5. This MATLAB simulation follows noninteracting particles in three dimensions under viscous drag and Gaussian random forcing.

## One particle

![A single particle moving in three dimensions with a fading cyan trail](brownian_single_particle.gif)

The bright marker shows the current position. The cyan trail fades with age, the dim line shows the earlier path, and the dotted line projects the particle onto the floor of the plot.

## Ten particles

![Ten independently moving particles distinguished by ten colors](brownian_ten_particles.gif)

Each particle has its own initial position and random kicks. The colors and bottom legend identify particles P1–P10. Both demonstrations use a drag coefficient of $\alpha=0.25$.

## Effect of drag

The three runs use the same ten particles, initial positions, and random kicks. Only $\alpha$ changes. The coordinate limits are set separately for each animation so the trajectories remain visible. Compare the on-screen RMS displacement, which measures how far the particles have moved from their starting points in model distance units.

| Drag coefficient $\alpha$ | Fraction of velocity retained per step | RMS displacement at step 240 | Animation |
| ---: | ---: | ---: | --- |
| 0.01 | 0.99 | 1498.53 | [Low drag](brownian_alpha_001.gif) |
| 0.1 | 0.90 | 236.73 | [Intermediate drag](brownian_alpha_01.gif) |
| 1 | 0 | 26.05 | [Complete damping of previous velocity](brownian_alpha_1.gif) |

Low drag lets a kick influence many later steps. At $\alpha=1$, the next velocity comes entirely from the newest random kick, which still causes motion in the following position update.

## Model

The simulation advances each position using the current velocity. Drag reduces the velocity carried into the next step. Independent Gaussian increments supply the random forcing.

$$
x_{k+1}=x_k+v_k\Delta t, \qquad
v_{k+1}=(1-\alpha\Delta t)v_k+\Delta W_k,
\qquad \Delta W_k\sim\mathcal{N}(0,\Delta t I_3).
$$

All runs use $\Delta t=1$, 240 steps, standard normal initial positions, and zero initial velocities. The single-particle run uses seed 5. The ten-particle runs use seed 1 for a controlled comparison. The reported RMS displacement is $\sqrt{\frac{1}{N}\sum_{i=1}^{N}\lVert x_{k,i}-x_{0,i}\rVert^2}$ across the $N$ particles.

## Run in MATLAB

Open this folder in MATLAB and run the desired function. Each function saves its GIFs beside the source files. Passing `false` suppresses figure windows, and the drag comparison returns a table of final RMS displacements.

```matlab
single_particle_brownian(false)
ten_particle_brownian(false)
results = brownian_alpha_analysis(false);
disp(results)
```

The [single-particle](single_particle_brownian.m), [ten-particle](ten_particle_brownian.m), and [drag comparison](brownian_alpha_analysis.m) functions call a shared [simulation function](simulate_brownian.m) and [GIF renderer](render_brownian_gif.m).
