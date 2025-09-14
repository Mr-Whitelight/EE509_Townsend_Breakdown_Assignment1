% Author: CHAN Yun Sang Ethan
% Description: Linear regression with breakpoint at x=0.3
% Clean up workspace and figures
clear; clc; close all;

% Original data points
x = [0.05; 0.1; 0.15; 0.2; 0.25; 0.3; 0.35; 0.4; 0.5];
y1 = [0.69315; 1.79176; 2.48491; 2.995732; 4.382027; 5.298317; 7.6009025; 9.9034876; 16.118096];
y2 = [0; 1.098612; 1.791759; 2.484907; 2.9957324; 4.60517; 6.907755; 8.699515; 12.206073];

% Split data at x=0.3
idx1 = x <= 0.3;  % First segment
idx2 = x >= 0.3;  % Second segment

% Force linear approximations to pass through origin (0,0)
% For the first segment, we'll use polyfit with the constraint that the intercept is 0
% For the second segment, we'll adjust the intercept to ensure continuity at x=0.3

% Fit linear models for y1 with intercept constraint
p11 = [x(idx1)] \ y1(idx1);  % Slope only (intercept forced to 0)
% Calculate the value at x=0.3 for continuity
y1_at_03 = p11 * 0.3;
% Fit second segment with constraint to pass through (0.3, y1_at_03)
x2_adj = x(idx2) - 0.3;  % Shift x so that x=0.3 becomes the new origin
y2_adj = y1(idx2) - y1_at_03;  % Shift y accordingly
p12_temp = x2_adj \ y2_adj;  % Slope for second segment
p12 = [p12_temp, y1_at_03 - p12_temp * 0.3];  % Convert back to original coordinates

% Fit linear models for y2 with intercept constraint
p21 = [x(idx1)] \ y2(idx1);  % Slope only (intercept forced to 0)
% Calculate the value at x=0.3 for continuity
y2_at_03 = p21 * 0.3;
% Fit second segment with constraint to pass through (0.3, y2_at_03)
x2_adj = x(idx2) - 0.3;  % Shift x so that x=0.3 becomes the new origin
y2_adj = y2(idx2) - y2_at_03;  % Shift y accordingly
p22_temp = x2_adj \ y2_adj;  % Slope for second segment
p22 = [p22_temp, y2_at_03 - p22_temp * 0.3];  % Convert back to original coordinates

% Create x values for plotting the linear fits
x1_fit = linspace(0, 0.3, 50);  % Start from 0
x2_fit = linspace(0.3, 0.7, 50);  % Extend to x=0.7

% Evaluate the linear fits
y1_fit1 = polyval([p11, 0], x1_fit);  % Intercept is 0
y1_fit2 = polyval(p12, x2_fit);
y2_fit1 = polyval([p21, 0], x1_fit);  % Intercept is 0
y2_fit2 = polyval(p22, x2_fit);

% Find the x-intercept where y=16.118096 on the E2 forecast line
% Solve: p22(1)*x + p22(2) = 16.118096
x_intercept = (16.118096 - p22(2)) / p22(1);

% Create figure with improved visualization
figure('Color', 'white', 'Position', [100, 100, 1000, 750]);
hold on;
grid on;
box on;

% Plot linear fits (solid lines for original range)
plot(x1_fit, y1_fit1, '-', 'Color', [0.85 0.1 0.1], 'LineWidth', 2.5);
plot(x2_fit(x2_fit <= 0.5), y1_fit2(x2_fit <= 0.5), '-', 'Color', [0.85 0.1 0.1], 'LineWidth', 2.5);
plot(x1_fit, y2_fit1, '-', 'Color', [0.1 0.1 0.85], 'LineWidth', 2.5);
plot(x2_fit(x2_fit <= 0.5), y2_fit2(x2_fit <= 0.5), '-', 'Color', [0.1 0.1 0.85], 'LineWidth', 2.5);

% Plot forecast lines (dashed lines for x>0.5)
forecast_idx = x2_fit > 0.5;
plot(x2_fit(forecast_idx), y1_fit2(forecast_idx), '--', 'Color', [0.85 0.1 0.1], 'LineWidth', 2.5);
plot(x2_fit(forecast_idx), y2_fit2(forecast_idx), '--', 'Color', [0.1 0.1 0.85], 'LineWidth', 2.5);

% Plot original data points
scatter(x, y1, 100, 'filled', 'MarkerFaceColor', [0.9 0.2 0.2], 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
scatter(x, y2, 100, 'filled', 'MarkerFaceColor', [0.2 0.2 0.9], 'MarkerEdgeColor', 'k', 'Marker', 'd', 'LineWidth', 1.5);

% Highlight the specific data points at x=0.5
scatter(0.5, 16.118096, 150, 'filled', 'MarkerFaceColor', [1 0.5 0], 'MarkerEdgeColor', 'k', 'LineWidth', 2);
scatter(0.5, 12.206073, 150, 'filled', 'MarkerFaceColor', [0 0.8 0.8], 'MarkerEdgeColor', 'k', 'Marker', 'd', 'LineWidth', 2);

% Add vertical line at breakpoint
line([0.3 0.3], ylim, 'Color', [0.5 0.5 0.5], 'LineStyle', '--', 'LineWidth', 2);

% Add labels and title with increased font sizes
xlabel('Electrode Gap Distance (cm)', 'FontSize', 20, 'FontWeight', 'bold');
ylabel('ln(I/I_O)', 'FontSize', 20, 'FontWeight', 'bold', 'Rotation', 90);
title('Piecewise Linear Regression with Origin Constraint and Forecast to x=0.7', 'FontSize', 18, 'FontWeight', 'bold');

% Add simplified legend
legend('E1 = 20 kV/cm', 'E2 = 10 kV/cm', ...
       'E1 Forecast', 'E2 Forecast', ...
       'E1 at x=0.5', 'E2 at x=0.5', 'Breakpoint (x=0.3)', ...
       'Location', 'northwest', 'FontSize', 16);

% Set axis limits
xlim([0, 0.75]);  % Extend x-axis to show forecast to 0.7
ylim([-1, 25]);   % Adjust y-axis to accommodate forecast

% Add text annotations with slope values
text(0.2, 22, sprintf('E1 Slope 1: %.2f', p11), 'Color', [0.85 0.1 0.1], 'FontWeight', 'bold', 'FontSize', 16);
text(0.4, 22, sprintf('E1 Slope 2: %.2f', p12(1)), 'Color', [0.85 0.1 0.1], 'FontWeight', 'bold', 'FontSize', 16);
text(0.2, 20, sprintf('E2 Slope 1: %.2f', p21), 'Color', [0.1 0.1 0.85], 'FontWeight', 'bold', 'FontSize', 16);
text(0.4, 20, sprintf('E2 Slope 2: %.2f', p22(1)), 'Color', [0.1 0.1 0.85], 'FontWeight', 'bold', 'FontSize', 16);

% Add dashed lines to highlight the actual data points at x=0.5
line([0.5, 0.5], [0, 16.118096], 'Color', [1 0.5 0], 'LineStyle', ':', 'LineWidth', 2);
line([0, 0.75], [16.118096, 16.118096], 'Color', [1 0.5 0], 'LineStyle', ':', 'LineWidth', 2); % Extended horizontal line
line([0.5, 0.5], [0, 12.206073], 'Color', [0 0.8 0.8], 'LineStyle', ':', 'LineWidth', 2);
line([0, 0.5], [12.206073, 12.206073], 'Color', [0 0.8 0.8], 'LineStyle', ':', 'LineWidth', 2);

% Add vertical line at the interception point
line([x_intercept, x_intercept], [0, 16.118096], 'Color', [0.5 0.5 0], 'LineStyle', '--', 'LineWidth', 2);

% Mark the interception point
scatter(x_intercept, 16.118096, 150, 'filled', 'MarkerFaceColor', [0.5 0.5 0], 'MarkerEdgeColor', 'k', 'LineWidth', 2);

% Add text annotations for the actual y-values at x=0.5
text(0.52, 16.118096+0.5, sprintf('y=%.4f', 16.118096), 'Color', [1 0.5 0], 'FontWeight', 'bold', 'FontSize', 14);
text(0.52, 12.206073+0.5, sprintf('y=%.4f', 12.206073), 'Color', [0 0.8 0.8], 'FontWeight', 'bold', 'FontSize', 14);

% Add text annotation for the interception point
text(x_intercept+0.02, 16.118096+0.5, sprintf('Intercept: x=%.3f', x_intercept), 'Color', [0.5 0.5 0], 'FontWeight', 'bold', 'FontSize', 14);

% Improve tick marks with increased font size
set(gca, 'FontSize', 16, 'TickDir', 'out', 'LineWidth', 1.5);

% Colorize the plot by adding a light background color
set(gca, 'Color', [0.95 0.95 0.97]);

hold off;

% Display slope information in command window
fprintf('E1 (20 kV/cm) slopes:\n');
fprintf('  First segment (x ≤ 0.3): slope = %.4f, intercept = 0 (forced)\n', p11);
fprintf('  Second segment (x ≥ 0.3): slope = %.4f, intercept = %.4f\n\n', p12(1), p12(2));

fprintf('E2 (10 kV/cm) slopes:\n');
fprintf('  First segment (x ≤ 0.3): slope = %.4f, intercept = 0 (forced)\n', p21);
fprintf('  Second segment (x ≥ 0.3): slope = %.4f, intercept = %.4f\n\n', p22(1), p22(2));

fprintf('Forecast values at x=0.7:\n');
fprintf('  E1: y = %.4f\n', polyval(p12, 0.7));
fprintf('  E2: y = %.4f\n', polyval(p22, 0.7));

fprintf('Interception point:\n');
fprintf('  Horizontal line y=16.118096 intercepts E2 forecast line at x=%.4f\n', x_intercept);
