function [position, velocity] = ten_particle_brownian(showAnimation)
%TEN_PARTICLE_BROWNIAN Simulate ten independent suspended particles in 3-D.
%   Run ten_particle_brownian to watch the animation and export a GIF.
%   Run ten_particle_brownian(false) to export without opening a window.
%   Each output is indexed by time step, coordinate, and particle number.

%% Set the run options
if nargin < 1
    showAnimation = true;
end
nParticles = 10;
alpha = 0.25;
seed = 1;

%% Simulate and export the animation
[position, velocity] = simulate_brownian(nParticles, alpha, seed);
outputFolder = fullfile(fileparts(mfilename('fullpath')), 'result');
outputPath = fullfile(outputFolder, 'brownian_ten_particles.gif');
render_brownian_gif(position, outputPath, showAnimation);
end
