function results = brownian_alpha_analysis(showAnimation)
%BROWNIAN_ALPHA_ANALYSIS Compare three drag coefficients for ten particles.
%   RESULTS = BROWNIAN_ALPHA_ANALYSIS() exports three GIFs and returns the
%   final RMS displacement for each run. Pass true to display the figures.

%% Set up the comparison
if nargin < 1
    showAnimation = false;
end

nParticles = 10;
seed = 1;
alphaValues = [0.01; 0.1; 1];
gifFiles = {'brownian_alpha_001.gif'; 'brownian_alpha_01.gif'; 'brownian_alpha_1.gif'};
outputFolder = fullfile(fileparts(mfilename('fullpath')), 'result');
finalRmsDisplacement = zeros(size(alphaValues));

%% Simulate, measure, and export each drag case
for caseIndex = 1:numel(alphaValues)
    alpha = alphaValues(caseIndex);

    % Resetting the same seed keeps initial positions and random kicks fixed.
    position = simulate_brownian(nParticles, alpha, seed);
    displacement = position(end, :, :) - position(1, :, :);
    finalRmsDisplacement(caseIndex) = sqrt(mean(sum(displacement .^ 2, 2), 3));

    outputPath = fullfile(outputFolder, gifFiles{caseIndex});
    render_brownian_gif(position, outputPath, showAnimation, alpha);
    fprintf('alpha = %g, final RMS displacement = %.2f\n', ...
        alpha, finalRmsDisplacement(caseIndex));
end

%% Return the comparison results
results = table(alphaValues, finalRmsDisplacement, string(gifFiles), ...
    'VariableNames', {'Alpha', 'FinalRMSDisplacement', 'GIFFile'});
end
