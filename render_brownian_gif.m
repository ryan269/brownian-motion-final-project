function render_brownian_gif(position, outputPath, showAnimation, alpha)
%RENDER_BROWNIAN_GIF Draw a simulated trajectory and save a looping GIF.
%   POSITION is indexed by time step, coordinate, and particle. Include
%   ALPHA for a parameter-analysis caption with the RMS displacement.

%% Make sure the output directory exists
outputFolder = fileparts(outputPath);
if ~isempty(outputFolder) && ~isfolder(outputFolder)
    [created, message] = mkdir(outputFolder);
    if ~created
        error('render_brownian_gif:CreateOutputFolder', ...
            'Could not create the output folder "%s": %s', outputFolder, message);
    end
end

%% Set up the figure and fixed three-dimensional axes
[nFrames, ~, nParticles] = size(position);
nSteps = nFrames - 1;
style = animationStyle(nParticles);
background = [0.035, 0.060, 0.102];
axisColor = [0.61, 0.71, 0.82];
headingColor = [0.89, 0.95, 1.00];
fig = figure('Name', style.title, 'NumberTitle', 'off', ...
    'Color', background, 'Visible', 'off', 'Resize', 'off', ...
    'Units', 'pixels', 'Position', [100, 100, style.figureSize], ...
    'InvertHardcopy', 'off', 'PaperPositionMode', 'auto');
if showAnimation
    fig.Visible = 'on';
else
    figureCleanup = onCleanup(@() delete(fig));
end

ax = axes(fig, 'Position', style.axesPosition, ...
    'FontName', 'Arial', 'FontSize', 11, 'Color', style.plotBackground, ...
    'XColor', axisColor, 'YColor', axisColor, 'ZColor', axisColor, ...
    'GridColor', [0.37, 0.55, 0.71], 'GridAlpha', 0.22, ...
    'SortMethod', 'childorder', 'TickDir', 'out');
hold(ax, 'on');
grid(ax, 'on');
box(ax, 'on');
xlabel(ax, 'x', 'Color', headingColor);
ylabel(ax, 'y', 'Color', headingColor);
zlabel(ax, 'z', 'Color', headingColor);
title(ax, style.title, 'FontSize', 19, 'FontWeight', 'normal', 'Color', headingColor);
stepLabel = subtitle(ax, sprintf('Step %03d / %03d', 0, nSteps), ...
    'FontSize', 11, 'Color', axisColor);

% Keep one model unit the same length on all three axes.
low = min(position, [], [1, 3]);
high = max(position, [], [1, 3]);
center = (low + high) / 2;
halfSpan = 0.55 * max(high - low);
xlim(ax, center(1) + [-halfSpan, halfSpan]);
ylim(ax, center(2) + [-halfSpan, halfSpan]);
zlim(ax, center(3) + [-halfSpan, halfSpan]);
daspect(ax, [1, 1, 1]);
view(ax, -38, 23);
axis(ax, 'vis3d');

%% Create the trajectory lines, particle markers, and legend
history = gobjects(1, nParticles);
trail = gobjects(1, nParticles);
markers = gobjects(nParticles, numel(style.markerSizes));
fade = linspace(0, 1, style.trailSteps + 1)'.^style.fadePower;
emptyTrail = NaN(2, style.trailSteps + 1);

for j = 1:nParticles
    history(j) = plot3(ax, NaN, NaN, NaN, '-', ...
        'Color', style.historyColors(j, :), 'LineWidth', style.historyWidth);
end
if nParticles == 1
    floorGuide = plot3(ax, NaN, NaN, NaN, ':', ...
        'Color', [0.30, 0.43, 0.54], 'LineWidth', 1);
    floorZ = ax.ZLim(1);
end

for j = 1:nParticles
    faded = style.trailStartColors(j, :);
    trailColors = faded + fade .* (style.trailEndColors(j, :) - faded);
    edgeColors = repmat(reshape(trailColors, 1, style.trailSteps + 1, 3), 2, 1, 1);
    % Two overlapping mesh rows give the 3-D line an interpolated color.
    trail(j) = surface(ax, emptyTrail, emptyTrail, emptyTrail, edgeColors, ...
        'FaceColor', 'none', 'EdgeColor', 'interp', 'LineWidth', style.trailWidth);
end

for layer = 1:numel(style.markerSizes)
    for j = 1:nParticles
        markers(j, layer) = plot3(ax, NaN, NaN, NaN, 'o', ...
            'MarkerSize', style.markerSizes(layer), ...
            'MarkerFaceColor', style.markerColors(j, :, layer), 'MarkerEdgeColor', 'none');
    end
end

if nParticles > 1
    key = legend(ax, markers(:, end), compose('P%d', 1:nParticles), ...
        'Location', 'southoutside', 'NumColumns', nParticles, 'Box', 'off', ...
        'Orientation', 'horizontal', 'TextColor', headingColor, 'FontSize', 10);
    key.Units = 'normalized';
    keyPosition = key.Position;
    keyPosition(1) = (1 - keyPosition(3)) / 2;
    keyPosition(2) = 0.055;
    key.Position = keyPosition;
    ax.Position = style.axesPosition;
end

%% Draw the time series and save each frame to the GIF
showDisplacement = nargin >= 4;
if showDisplacement
    displacement = position - position(1, :, :);
    rmsDisplacement = sqrt(mean(sum(displacement.^2, 2), 3));
end
temporaryGif = [tempname(outputFolder), '.gif'];
gifCleanup = onCleanup(@() removeTemporaryGif(temporaryGif));
frameDelay = 0.04;

for k = 1:nFrames
    firstTrailRow = max(1, k - style.trailSteps);
    % Repeat the initial position until there is a full trail to display.
    trailRows = max(1, (k - style.trailSteps):k);
    for j = 1:nParticles
        set(history(j), 'XData', position(1:firstTrailRow, 1, j), ...
            'YData', position(1:firstTrailRow, 2, j), 'ZData', position(1:firstTrailRow, 3, j));
        set(trail(j), 'XData', repmat(position(trailRows, 1, j).', 2, 1), ...
            'YData', repmat(position(trailRows, 2, j).', 2, 1), ...
            'ZData', repmat(position(trailRows, 3, j).', 2, 1));
        set(markers(j, :), 'XData', position(k, 1, j), ...
            'YData', position(k, 2, j), 'ZData', position(k, 3, j));
    end

    if nParticles == 1
        set(floorGuide, 'XData', repmat(position(k, 1), 1, 2), ...
            'YData', repmat(position(k, 2), 1, 2), 'ZData', [floorZ, position(k, 3)]);
    end
    stepText = sprintf('Step %03d / %03d', k - 1, nSteps);
    if showDisplacement
        stepText = sprintf('%s   |   \\alpha = %g   |   RMS displacement = %.1f', ...
            stepText, alpha, rmsDisplacement(k));
    end
    stepLabel.String = stepText;
    drawnow;

    rgbFrame = print(fig, '-RGBImage', '-r96');
    [indexedFrame, colorMap] = rgb2ind(rgbFrame, 256, 'nodither');
    if k == 1
        imwrite(indexedFrame, colorMap, temporaryGif, ...
            'LoopCount', Inf, 'DelayTime', frameDelay);
    else
        imwrite(indexedFrame, colorMap, temporaryGif, ...
            'WriteMode', 'append', 'DelayTime', frameDelay);
    end
end

% Replace the previous file only after the export is complete.
movefile(temporaryGif, outputPath, 'f');
fprintf('Saved animation to %s\n', outputPath);
end

function style = animationStyle(nParticles)
%% Color and layout settings for the single- and ten-particle scenes
style.plotBackground = [0.048, 0.082, 0.135];
if nParticles == 1
    style.title = 'Brownian motion of a suspended particle';
    style.figureSize = [820, 600];
    style.axesPosition = [0.12, 0.12, 0.76, 0.73];
    style.trailSteps = 42;
    style.fadePower = 1.35;
    style.historyWidth = 1.05;
    style.trailWidth = 2.6;
    style.historyColors = [0.19, 0.34, 0.43];
    style.trailStartColors = [0.21, 0.40, 0.50];
    style.trailEndColors = [0.38, 0.93, 0.98];
    style.markerSizes = [19, 12, 6.5];
    style.markerColors = cat(3, [0.28, 0.21, 0.20], [0.58, 0.38, 0.23], [1, 0.82, 0.52]);
else
    colors = [63, 221, 210; 255, 174, 75; 255, 109, 126; 195, 159, 255; ...
        112, 164, 255; 180, 226, 99; 246, 127, 219; 246, 230, 126; ...
        108, 225, 156; 211, 228, 247] / 255;
    colorOffset = colors - style.plotBackground;
    style.title = 'Brownian motion of ten suspended particles';
    style.figureSize = [940, 690];
    style.axesPosition = [0.11, 0.15, 0.78, 0.72];
    style.trailSteps = 35;
    style.fadePower = 1.45;
    style.historyWidth = 0.85;
    style.trailWidth = 2.1;
    style.historyColors = style.plotBackground + 0.18 * colorOffset;
    style.trailStartColors = style.plotBackground + 0.23 * colorOffset;
    style.trailEndColors = colors;
    style.markerSizes = [11, 6];
    halos = style.plotBackground + 0.29 * colorOffset;
    style.markerColors = cat(3, halos, colors);
end
end

function removeTemporaryGif(filename)
if isfile(filename)
    delete(filename);
end
end
