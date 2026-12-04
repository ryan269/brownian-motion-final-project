# Brownian motion of suspended particles

Final Project 5. This MATLAB simulation follows noninteracting particles in three dimensions under viscous drag and Gaussian random forcing.

## One particle

![A single particle moving in three dimensions with a fading cyan trail](result/brownian_single_particle.gif)

The bright marker shows the current position. The cyan trail fades with time, the dim line shows the earlier path, and the dotted line projects the particle onto the x-y plane of the plot.

**Does the simulated motion resemble that of a small particle suspended in a fluid?** Yes. The particle maintains its direction over short intervals and changes course as subsequent random impulses alter its velocity. At $\alpha=0.25$, each update retains 75% of the previous velocity and adds a Gaussian kick.

## Ten particles

![Ten independently moving particles distinguished by ten colors](result/brownian_ten_particles.gif)

The same update equations apply to all ten particles, each with its own initial position and independent random kicks. The particles move without collisions in a prescribed fluid that they do not affect. The colors and bottom legend identify particles P1–P10. Both demonstrations use a drag coefficient of $\alpha=0.25$.

## Effect of drag (extension)

The three runs use the same ten particles, initial positions, and random kicks. Only $\alpha$ changes. The coordinate limits are set separately for each animation so the trajectories remain visible. Compare the on-screen RMS displacement, which measures how far the particles have moved from their starting points in model distance units.

| Drag coefficient $\alpha$ | Fraction of velocity retained per step | RMS displacement at step 240 | Animation |
| ---: | ---: | ---: | --- |
| 0.01 | 0.99 | 1498.53 | [Low drag](result/brownian_alpha_001.gif) |
| 0.1 | 0.90 | 236.73 | [Intermediate drag](result/brownian_alpha_01.gif) |
| 1 | 0 | 26.05 | [Complete damping of previous velocity](result/brownian_alpha_1.gif) |

Lower drag lets a kick influence more subsequent steps. In these runs, the final RMS displacement decreased as $\alpha$ increased. At $\alpha=1$, the newest kick determines the next velocity and still causes motion in the following position update.

### Drag coefficient 0.01

![Ten particles with low drag and a final RMS displacement of 1498.53 model units](result/brownian_alpha_001.gif)

### Drag coefficient 0.1

![Ten particles with intermediate drag and a final RMS displacement of 236.73 model units](result/brownian_alpha_01.gif)

### Drag coefficient 1

![Ten particles with a final RMS displacement of 26.05 model units and no velocity retained between steps](result/brownian_alpha_1.gif)

## Model

With unit mass, Newton's second law $F=ma$ gives the velocity response to viscous drag and random forcing. The position and velocity vectors $x$ and $v$ obey $dx=v\,dt$ and $dv=-\alpha v\,dt+dW$, where $\alpha>0$ is the drag coefficient and $W$ is standard three-dimensional Brownian motion. The MATLAB simulation updates position $x_k$ and velocity $v_k$ at each step $k$ using

$$
x_{k+1}=x_k+v_k\Delta t, \qquad
v_{k+1}=(1-\alpha\Delta t)v_k+\Delta W_k,
\qquad \Delta W_k\sim\mathcal{N}(0,\Delta t I_3).
$$

All runs use $\Delta t=1$, 240 steps, standard normal initial positions, and zero initial velocities. The single-particle run uses seed 5. The ten-particle runs use seed 1 for a controlled comparison. The reported RMS displacement is $\sqrt{\frac{1}{N}\sum_{i=1}^{N}\lVert x_{k,i}-x_{0,i}\rVert^2}$ across the $N$ particles.

MATLAB draws an independent Gaussian increment for each coordinate, particle, and time step. The simulator uses the current velocity in the position update and stores the trajectories. The renderer draws each saved step with fixed axis limits throughout each animation.

## Code structure

The project contains five MATLAB files. The three entry points use the same simulation and rendering functions.

| MATLAB file | Purpose |
| --- | --- |
| [`single_particle_brownian.m`](single_particle_brownian.m) | Simulates one suspended particle and exports its 3D trajectory as a GIF. |
| [`ten_particle_brownian.m`](ten_particle_brownian.m) | Simulates ten independent particles and exports their trajectories together as a GIF. |
| [`brownian_alpha_analysis.m`](brownian_alpha_analysis.m) | Compares three drag coefficients using the same initial positions and random kicks, exports a GIF for each case, and returns a table of final RMS displacements. |
| [`simulate_brownian.m`](simulate_brownian.m) | Advances particle positions and velocities under viscous drag and Gaussian random forcing. |
| [`render_brownian_gif.m`](render_brownian_gif.m) | Draws the 3D trajectories and saves a looping GIF. For the drag comparison, it also displays the RMS displacement at each step. |

## Run in MATLAB

Open this folder in MATLAB and run the desired function. Each entry point saves its GIFs to the [result/](result/) folder, creating it if needed. Passing `false` suppresses figure windows, and the drag comparison returns a table of final RMS displacements.

```matlab
single_particle_brownian(false)
ten_particle_brownian(false)
results = brownian_alpha_analysis(false);
disp(results)
```
