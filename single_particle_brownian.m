function [position, velocity] = single_particle_brownian(showAnimation)
%SINGLE_PARTICLE_BROWNIAN Simulate and animate one suspended particle in 3-D.
%   Run single_particle_brownian to watch the animation and export a GIF.
%   Run single_particle_brownian(false) to export without opening a window.
%   Row k+1 contains the state after k time steps.

%% Set the run options
if nargin < 1
    showAnimation = true;
end
nParticles = 1;
alpha = 0.25;
seed = 5;

%% Simulate and export the animation
[position, velocity] = simulate_brownian(nParticles, alpha, seed);
outputFolder = fullfile(fileparts(mfilename('fullpath')), 'result');
outputPath = fullfile(outputFolder, 'brownian_single_particle.gif');
render_brownian_gif(position, outputPath, showAnimation);
end
