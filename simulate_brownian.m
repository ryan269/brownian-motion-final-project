function [position, velocity] = simulate_brownian(nParticles, alpha, seed)
%SIMULATE_BROWNIAN Step independent particles through viscous drag and noise.
%   Outputs are indexed by time step, coordinate, and particle number.
%   Row 1 contains the initial state. The same seed reproduces the same
%   starting positions and random kicks for a fixed particle count.

%% Set the simulation length and time step
nSteps = 240;
dt = 1;
retainedVelocity = 1 - alpha * dt;

%% Initialize the particles and draw independent Gaussian kicks
stream = RandStream('mt19937ar', 'Seed', seed);
position = zeros(nSteps + 1, 3, nParticles);
velocity = zeros(nSteps + 1, 3, nParticles);
position(1, :, :) = randn(stream, 1, 3, nParticles);
kicks = sqrt(dt) .* randn(stream, nSteps, 3, nParticles);

%% Advance position and velocity one step at a time
for k = 1:nSteps
    currentVelocity = velocity(k, :, :);
    position(k + 1, :, :) = position(k, :, :) + dt .* currentVelocity;
    velocity(k + 1, :, :) = retainedVelocity .* currentVelocity + kicks(k, :, :);
end
end
