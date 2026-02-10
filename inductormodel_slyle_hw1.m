%% HW: Inductor Modeling & Simulation (Solenoid)
% Compare long-solenoid approximation vs Wheeler correction
% Sweep aspect ratio alpha = l / r

clear; clc; close all;

%% ----------------------- USER PARAMETERS -----------------------
N = 300;              % turns
r_m = 0.015;           % radius in meters (2.0 cm)  [Setup A default]
% alpha = [0.5 1 2 3 5 8 10 15 20 30];   % aspect ratio sweep l/r
alpha = linspace(0.5, 30, 300); % aspect ratio sweep l/r

mu0 = 4*pi*1e-7;      % H/m
in_per_m = 39.37007874015748; % exact-ish conversion


%% ----------------------- GEOMETRY SWEEP -----------------------
l_m = alpha .* r_m;              % length in meters
A = pi * r_m^2;                  % cross-sectional area (m^2)


for i = 1:length(alpha)
    
    %% ----------------------- MODELS -----------------------
    % 1) Long-solenoid approximation (air core)
    L_ideal_H = mu0 * (N^2) * A ./ l_m;   % Henries
    
    % 2) Wheeler single-layer solenoid formula
    % Wheeler expects r and l in INCHES and returns microhenries (uH):
    % L_uH = (r^2 * N^2) / (9r + 10l)
    r_in = r_m * in_per_m;
    l_in = l_m * in_per_m;
    
    L_wheeler_uH = (r_in.^2 .* N.^2) ./ (9*r_in + 10*l_in);
    L_wheeler_H  = L_wheeler_uH * 1e-6;
end

%% ----------------------- ERROR METRICS -----------------------
DeltaL_H = abs(L_wheeler_H - L_ideal_H);
DeltaL_uH = DeltaL_H * 1e6;                         % convert to µH

pctDiff  = 100 * (L_ideal_H - L_wheeler_H) ./ L_wheeler_H;  % signed percent diff




%% ----------------------- CREATE TABLE -----------------------
% Create a MATLAB table with error metrics
T = table(alpha', l_m'*100, L_ideal_H'*1e6, L_wheeler_H'*1e6, DeltaL_uH', pctDiff', ...
    'VariableNames', {'Alpha', 'Length_cm', 'L_ideal_uH', 'L_wheeler_uH', 'Delta_L_uH', 'Percent_Diff'});

% Create a figure for the table
fig = uifigure('Name', 'Solenoid Inductance Comparison', ...
               'Position', [100 100 950 400]);

% Create a UI table
uit = uitable(fig, 'Data', T, ...
              'Position', [20 20 910 360], ...
              'ColumnName', {'α (l/r)', 'Length (cm)', 'L_ideal (µH)', 'L_wheeler (µH)', 'ΔL (µH)', '% Diff'}, ...
              'RowName', {});

% Format the columns
uit.ColumnFormat = {'bank', 'bank', 'bank', 'bank', 'bank', 'bank'};
uit.ColumnWidth = {80, 120, 120, 120, 120, 100};

% Also print to command window
disp('Solenoid Inductance Comparison with Error Metrics:');
disp(T);




%% ----------------------- TABLE OUTPUT -----------------------
T = table(alpha(:), l_m(:), L_ideal_H(:), L_wheeler_H(:), DeltaL_H(:), pctDiff(:), ...
    'VariableNames', {'alpha_l_over_r','length_m','L_ideal_H','L_wheeler_H','absDiff_H','pctDiff_vs_Wheeler'})

disp('--- Results Table ---');
disp(T);

% Optional: save to CSV for students to include in report
% writetable(T, 'inductor_sweep_results.csv');

%% ----------------------- PLOT 1: L vs alpha -----------------------
figure;
plot(alpha, L_ideal_H, '-', 'LineWidth', 1.5); hold on;
plot(alpha, L_wheeler_H, '-', 'LineWidth', 1.5);
grid on;
xlabel('alpha = l/r');
ylabel('Inductance L (H)');
title(sprintf('Inductance vs Aspect Ratio (N=%d, r=%.3f m)', N, r_m));
legend('Long-solenoid L_{ideal}', 'Wheeler L_{Wheeler}', 'Location', 'northeast');

%% ----------------------- PLOT 2: Percent difference vs alpha -----------------------
figure;
plot(alpha, pctDiff, '-', 'LineWidth', 1.5, 'DisplayName', 'Percent Difference');
grid on;
xlabel('alpha = l/r');
ylabel('Percent Difference (%)');
title('Percent Difference: (L_{ideal} - L_{Wheeler}) / L_{Wheeler}');
hold on;

%% ----------------------- FIND CROSSOVER POINTS -----------------------
% Find where percent difference crosses 5% and 1% thresholds

% Find index where pctDiff first drops below 5%
idx_5pct = find(abs(pctDiff) < 5, 1, 'first');
if ~isempty(idx_5pct)
    alpha_5pct = alpha(idx_5pct);
    pctDiff_5pct = pctDiff(idx_5pct);
    fprintf('The ideal model is within 5%% of Wheeler at alpha = %.2f (l/r)\n', alpha_5pct);
else
    fprintf('The ideal model never gets within 5%% of Wheeler in this range.\n');
end

% Find index where pctDiff first drops below 1%
idx_1pct = find(abs(pctDiff) < 1, 1, 'first');
if ~isempty(idx_1pct)
    alpha_1pct = alpha(idx_1pct);
    pctDiff_1pct = pctDiff(idx_1pct);
    fprintf('The ideal model is within 1%% of Wheeler at alpha = %.2f (l/r)\n', alpha_1pct);
else
    fprintf('The ideal model never gets within 1%% of Wheeler in this range.\n');
end

%% ----------------------- ANNOTATE PLOT 2 WITH CROSSOVER POINTS -----------------------
% Add 5% threshold lines (gray)
yline(5, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, 'DisplayName', '±5% tolerance');
yline(-5, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, 'HandleVisibility', 'off');

% Add 1% threshold lines (green)
yline(1, '--g', 'LineWidth', 1.5, 'DisplayName', '±1% tolerance');
yline(-1, '--g', 'LineWidth', 1.5, 'HandleVisibility', 'off');

% Mark the 5% crossover point
if ~isempty(idx_5pct)
    plot(alpha_5pct, pctDiff_5pct, 'ro', 'MarkerSize', 10, 'LineWidth', 2, ...
        'DisplayName', sprintf('5%% crossover (\\alpha = %.2f)', alpha_5pct));
    xline(alpha_5pct, ':', 'Color', 'r', 'LineWidth', 1.5, 'Alpha', 0.5, ...
        'HandleVisibility', 'off');
end

% Mark the 1% crossover point (hidden from legend)
if ~isempty(idx_1pct)
    plot(alpha_1pct, pctDiff_1pct, 'mo', 'MarkerSize', 10, 'LineWidth', 2, ...
        'HandleVisibility', 'off');
    xline(alpha_1pct, ':', 'Color', 'm', 'LineWidth', 1.5, 'Alpha', 0.5, ...
        'HandleVisibility', 'off');
end

% Add legend with only selected items
legend('Location', 'northeast', 'FontSize', 10);

hold off;

%% Generate Report 
%% ----------------------- GENERATE REPORT -----------------------
import mlreportgen.report.*
import mlreportgen.dom.*

% Make sure figures are fully rendered
drawnow;
pause(0.5);

% Manually specify figure numbers (skip the uifigure)
fig1 = figure(1);  % First plot
fig2 = figure(2);  % Second plot

% Bring figures to front and capture
figure(fig1);
drawnow;
pause(0.2);
frame1 = getframe(fig1);

figure(fig2);
drawnow;
pause(0.2);
frame2 = getframe(fig2);

% Save frames as images
imwrite(frame1.cdata, 'temp_fig1.png');
imwrite(frame2.cdata, 'temp_fig2.png');

% Create report
rpt = Report('Solenoid_Report', 'pdf');

% Title Page
tp = TitlePage;
tp.Title = 'Solenoid Inductance Analysis';
tp.Subtitle = 'Comparison of Long-Solenoid vs Wheeler Formulas';
tp.Author = 'Sean';
tp.PubDate = datestr(now);
add(rpt, tp);

% Add Results Table with better formatting
ch1 = Chapter('Title', 'Results');
add(ch1, Paragraph('Inductance comparison results:'));

% Filter table to only show specific alpha values
alpha_subset = [0.5 1 2 3 5 8 10 15 20 30];
tableHeaders = {'Alpha (l/r)', 'Length (m)', 'L ideal (H)', 'L Wheeler (H)', 'Delta L (H)', '% Diff'};
tableData = cell(length(alpha_subset), 6);

% Find closest matches for each alpha value
for j = 1:length(alpha_subset)
    % Find the index of the closest alpha value in the table
    [~, idx] = min(abs(T.alpha_l_over_r - alpha_subset(j)));
    
    tableData{j,1} = sprintf('%.1f', T.alpha_l_over_r(idx));
    tableData{j,2} = sprintf('%.4f', T.length_m(idx));
    tableData{j,3} = sprintf('%.6f', T.L_ideal_H(idx));
    tableData{j,4} = sprintf('%.6f', T.L_wheeler_H(idx));
    tableData{j,5} = sprintf('%.6f', T.absDiff_H(idx));
    tableData{j,6} = sprintf('%.2f', T.pctDiff_vs_Wheeler(idx));
end

formalT = FormalTable(tableHeaders, tableData);
formalT.Style = {Border('solid'), ColSep('solid'), RowSep('solid'), Width('100%')};
formalT.TableEntriesStyle = {FontSize('11pt'), HAlign('center')};
formalT.Header.Style = {Bold, BackgroundColor('lightblue'), FontSize('12pt')};
add(ch1, formalT);
add(rpt, ch1);

% Add Plots with better spacing
ch2 = Chapter('Title', 'Graphical Analysis');

sec1 = Section('Title', 'Inductance vs Aspect Ratio');
add(sec1, Paragraph('The following plot shows how inductance decreases as the aspect ratio increases for both the ideal long-solenoid approximation and the Wheeler finite-length correction formula.'));
img1 = Image('temp_fig1.png');
img1.Width = '6in';
img1.Height = '4in';
add(sec1, img1);
add(ch2, sec1);

sec2 = Section('Title', 'Percent Difference Analysis');
add(sec2, Paragraph('The percent difference shows that the Wheeler formula predicts lower inductance values, with the largest discrepancy at low aspect ratios (short, fat coils).'));
img2 = Image('temp_fig2.png');
img2.Width = '6in';
img2.Height = '4in';
add(sec2, img2);
add(ch2, sec2);

add(rpt, ch2);

% Add Conclusions
ch3 = Chapter('Title', 'Conclusions');
add(ch3, Paragraph(sprintf('For a solenoid with N=%d turns and radius r=%.1f cm:', N, r_m*100)));
ul = UnorderedList({
    sprintf('Maximum percent difference: %.1f%% at aspect ratio %.1f', max(abs(pctDiff)), alpha(1)), ...
    sprintf('Minimum percent difference: %.1f%% at aspect ratio %.1f', min(abs(pctDiff)), alpha(end)), ...
    'The Wheeler formula accounts for finite-length effects and provides more accurate predictions for practical solenoids', ...
    'At high aspect ratios (long, thin coils), both formulas converge'
});
add(ch3, ul);
add(rpt, ch3);

% Generate
close(rpt);
rptview(rpt);
fprintf('Report saved: %s\n', rpt.OutputPath);

% Clean up temporary files
delete('temp_fig1.png');
delete('temp_fig2.png');