%% HW: Inductor Modeling & Simulation (Solenoid)
% Compare long-solenoid approximation vs Wheeler correction
% Sweep aspect ratio alpha = l / r

clear; clc; close all;

%% ----------------------- USER PARAMETERS -----------------------
N = 300;              % turns
r_m = 0.015;           % radius in meters (1.5 cm)
mu0 = 4*pi*1e-7;      % H/m
in_per_m = 39.37007874015748; % exact-ish conversion

%% =====================================================================
%% ANALYSIS 1: Standard Range (alpha = 0.5 to 30)
%% =====================================================================
alpha = linspace(0.5, 30, 300); % aspect ratio sweep l/r

%% ----------------------- GEOMETRY SWEEP -----------------------
l_m = alpha .* r_m;              % length in meters
A = pi * r_m^2;                  % cross-sectional area (m^2)

for i = 1:length(alpha)
    %% ----------------------- MODELS -----------------------
    % 1) Long-solenoid approximation (air core)
    L_ideal_H = mu0 * (N^2) * A ./ l_m;   % Henries
    
    % 2) Wheeler single-layer solenoid formula
    r_in = r_m * in_per_m;
    l_in = l_m * in_per_m;
    
    L_wheeler_uH = (r_in.^2 .* N.^2) ./ (9*r_in + 10*l_in);
    L_wheeler_H  = L_wheeler_uH * 1e-6;
end

%% ----------------------- ERROR METRICS -----------------------
DeltaL_H = abs(L_wheeler_H - L_ideal_H);
DeltaL_uH = DeltaL_H * 1e6;
pctDiff  = 100 * (L_ideal_H - L_wheeler_H) ./ L_wheeler_H;

%% ----------------------- CREATE TABLE -----------------------
T = table(alpha', l_m'*100, L_ideal_H'*1e6, L_wheeler_H'*1e6, DeltaL_uH', pctDiff', ...
    'VariableNames', {'Alpha', 'Length_cm', 'L_ideal_uH', 'L_wheeler_uH', 'Delta_L_uH', 'Percent_Diff'});

fig = uifigure('Name', 'Solenoid Inductance Comparison', ...
               'Position', [100 100 950 400]);
uit = uitable(fig, 'Data', T, ...
              'Position', [20 20 910 360], ...
              'ColumnName', {'α (l/r)', 'Length (cm)', 'L_ideal (µH)', 'L_wheeler (µH)', 'ΔL (µH)', '% Diff'}, ...
              'RowName', {});
uit.ColumnFormat = {'bank', 'bank', 'bank', 'bank', 'bank', 'bank'};
uit.ColumnWidth = {80, 120, 120, 120, 120, 100};

disp('Solenoid Inductance Comparison with Error Metrics:');
disp(T);

%% ----------------------- TABLE OUTPUT -----------------------
T = table(alpha(:), l_m(:), L_ideal_H(:), L_wheeler_H(:), DeltaL_H(:), pctDiff(:), ...
    'VariableNames', {'alpha_l_over_r','length_m','L_ideal_H','L_wheeler_H','absDiff_H','pctDiff_vs_Wheeler'});

disp('--- Results Table ---');
disp(T);

%% ----------------------- PLOT 1: L vs alpha (0-30) -----------------------
figure;
plot(alpha, L_ideal_H, '-', 'LineWidth', 1.5); hold on;
plot(alpha, L_wheeler_H, '-', 'LineWidth', 1.5);
grid on;
xlabel('alpha = l/r');
ylabel('Inductance L (H)');
title(sprintf('Inductance vs Aspect Ratio (N=%d, r=%.3f m)', N, r_m));
legend('Long-solenoid L_{ideal}', 'Wheeler L_{Wheeler}', 'Location', 'northeast');

%% ----------------------- PLOT 2: Percent difference vs alpha (0-30) -----------------------
figure;
plot(alpha, pctDiff, '-', 'LineWidth', 1.5, 'DisplayName', 'Percent Difference');
grid on;
xlabel('alpha = l/r');
ylabel('Percent Difference (%)');
title('Percent Difference: (L_{ideal} - L_{Wheeler}) / L_{Wheeler}');
hold on;

%% ----------------------- FIND CROSSOVER POINTS -----------------------
idx_5pct = find(abs(pctDiff) < 5, 1, 'first');
if ~isempty(idx_5pct)
    alpha_5pct = alpha(idx_5pct);
    pctDiff_5pct = pctDiff(idx_5pct);
    fprintf('Range 0-30: The ideal model is within 5%% of Wheeler at alpha = %.2f (l/r)\n', alpha_5pct);
end

idx_1pct = find(abs(pctDiff) < 1, 1, 'first');
if ~isempty(idx_1pct)
    alpha_1pct = alpha(idx_1pct);
    pctDiff_1pct = pctDiff(idx_1pct);
    fprintf('Range 0-30: The ideal model is within 1%% of Wheeler at alpha = %.2f (l/r)\n', alpha_1pct);
else
    fprintf('Range 0-30: The ideal model never gets within 1%% of Wheeler in this range.\n');
end

%% ----------------------- ANNOTATE PLOT 2 -----------------------
yline(5, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, 'DisplayName', '±5% tolerance');
yline(-5, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, 'HandleVisibility', 'off');
yline(1, '--g', 'LineWidth', 1.5, 'DisplayName', '±1% tolerance');
yline(-1, '--g', 'LineWidth', 1.5, 'HandleVisibility', 'off');

if ~isempty(idx_5pct)
    plot(alpha_5pct, pctDiff_5pct, 'ro', 'MarkerSize', 10, 'LineWidth', 2, ...
        'DisplayName', sprintf('5%% crossover (\\alpha = %.2f)', alpha_5pct));
    xline(alpha_5pct, ':', 'Color', 'r', 'LineWidth', 1.5, 'Alpha', 0.5, 'HandleVisibility', 'off');
end

if ~isempty(idx_1pct)
    plot(alpha_1pct, pctDiff_1pct, 'mo', 'MarkerSize', 10, 'LineWidth', 2, 'HandleVisibility', 'off');
    xline(alpha_1pct, ':', 'Color', 'm', 'LineWidth', 1.5, 'Alpha', 0.5, 'HandleVisibility', 'off');
end

legend('Location', 'northeast', 'FontSize', 10);
hold off;

%% =====================================================================
%% ANALYSIS 2: Extended Range (alpha = 0.5 to 150) - To show 1% crossover
%% =====================================================================
fprintf('\n=== EXTENDED RANGE ANALYSIS (0-150) ===\n');
alpha_ext = linspace(0.5, 150, 500); % Extended aspect ratio sweep

%% ----------------------- GEOMETRY SWEEP (EXTENDED) -----------------------
l_m_ext = alpha_ext .* r_m;
A_ext = pi * r_m^2;

for i = 1:length(alpha_ext)
    L_ideal_H_ext = mu0 * (N^2) * A_ext ./ l_m_ext;
    
    r_in_ext = r_m * in_per_m;
    l_in_ext = l_m_ext * in_per_m;
    
    L_wheeler_uH_ext = (r_in_ext.^2 .* N.^2) ./ (9*r_in_ext + 10*l_in_ext);
    L_wheeler_H_ext  = L_wheeler_uH_ext * 1e-6;
end

%% ----------------------- ERROR METRICS (EXTENDED) -----------------------
DeltaL_H_ext = abs(L_wheeler_H_ext - L_ideal_H_ext);
pctDiff_ext  = 100 * (L_ideal_H_ext - L_wheeler_H_ext) ./ L_wheeler_H_ext;

%% ----------------------- PLOT 3: Percent difference vs alpha (0-150) -----------------------
figure;
plot(alpha_ext, pctDiff_ext, '-', 'LineWidth', 1.5, 'DisplayName', 'Percent Difference');
grid on;
xlabel('alpha = l/r');
ylabel('Percent Difference (%)');
title('Percent Difference - Extended Range: (L_{ideal} - L_{Wheeler}) / L_{Wheeler}');
hold on;

%% ----------------------- FIND CROSSOVER POINTS (EXTENDED) -----------------------
idx_5pct_ext = find(abs(pctDiff_ext) < 5, 1, 'first');
if ~isempty(idx_5pct_ext)
    alpha_5pct_ext = alpha_ext(idx_5pct_ext);
    pctDiff_5pct_ext = pctDiff_ext(idx_5pct_ext);
    fprintf('Range 0-150: The ideal model is within 5%% of Wheeler at alpha = %.2f (l/r)\n', alpha_5pct_ext);
end

idx_1pct_ext = find(abs(pctDiff_ext) < 1, 1, 'first');
if ~isempty(idx_1pct_ext)
    alpha_1pct_ext = alpha_ext(idx_1pct_ext);
    pctDiff_1pct_ext = pctDiff_ext(idx_1pct_ext);
    fprintf('Range 0-150: The ideal model is within 1%% of Wheeler at alpha = %.2f (l/r)\n', alpha_1pct_ext);
else
    fprintf('Range 0-150: The ideal model never gets within 1%% of Wheeler in this range.\n');
end

%% ----------------------- ANNOTATE PLOT 3 (EXTENDED) -----------------------
yline(5, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, 'DisplayName', '±5% tolerance');
yline(-5, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, 'HandleVisibility', 'off');
yline(1, '--g', 'LineWidth', 1.5, 'DisplayName', '±1% tolerance');
yline(-1, '--g', 'LineWidth', 1.5, 'HandleVisibility', 'off');

if ~isempty(idx_5pct_ext)
    plot(alpha_5pct_ext, pctDiff_5pct_ext, 'ro', 'MarkerSize', 10, 'LineWidth', 2, ...
        'DisplayName', sprintf('5%% crossover (\\alpha = %.2f)', alpha_5pct_ext));
    xline(alpha_5pct_ext, ':', 'Color', 'r', 'LineWidth', 1.5, 'Alpha', 0.5, 'HandleVisibility', 'off');
end

if ~isempty(idx_1pct_ext)
    plot(alpha_1pct_ext, pctDiff_1pct_ext, 'mo', 'MarkerSize', 10, 'LineWidth', 2, ...
        'DisplayName', sprintf('1%% crossover (\\alpha = %.2f)', alpha_1pct_ext));
    xline(alpha_1pct_ext, ':', 'Color', 'm', 'LineWidth', 1.5, 'Alpha', 0.5);
end

legend('Location', 'northeast', 'FontSize', 10);
hold off;

%% =====================================================================
%% Generate Report with Both Analyses
%% =====================================================================
import mlreportgen.report.*
import mlreportgen.dom.*

drawnow;
pause(0.5);

% Capture 3 figures (L vs alpha, % diff standard, % diff extended)
fig1 = figure(1);
fig2 = figure(2);
fig3 = figure(3);

figure(fig1); drawnow; pause(0.2); frame1 = getframe(fig1);
figure(fig2); drawnow; pause(0.2); frame2 = getframe(fig2);
figure(fig3); drawnow; pause(0.2); frame3 = getframe(fig3);

imwrite(frame1.cdata, 'temp_fig1.png');
imwrite(frame2.cdata, 'temp_fig2.png');
imwrite(frame3.cdata, 'temp_fig3.png');

% Create report
rpt = Report('Solenoid_Report', 'pdf');

tp = TitlePage;
tp.Title = 'Solenoid Inductance Analysis';
tp.Subtitle = 'ECE 43325332 Homework 1';
tp.Author = 'Sean Lyle R11812648';
tp.PubDate = datestr(now,'dd-mmm-yyyy');
add(rpt, tp);

% Chapter 1: Results Table (on its own page)
ch1 = Chapter('Title', 'Results');
add(ch1, Paragraph('Inductance comparison results (standard range):'));

alpha_subset = [0.5 1 2 3 5 8 10 15 20 30 50 100 150];
tableHeaders = {'Alpha (l/r)', 'Length (m)', 'L ideal (H)', 'L Wheeler (H)', 'Delta L (H)', '% Diff'};
tableData = cell(length(alpha_subset), 6);

for j = 1:length(alpha_subset)
    % Use extended range data for values > 30
    if alpha_subset(j) <= 30
        [~, idx] = min(abs(T.alpha_l_over_r - alpha_subset(j)));
        tableData{j,1} = sprintf('%.1f', T.alpha_l_over_r(idx));
        tableData{j,2} = sprintf('%.4f', T.length_m(idx));
        tableData{j,3} = sprintf('%.6f', T.L_ideal_H(idx));
        tableData{j,4} = sprintf('%.6f', T.L_wheeler_H(idx));
        tableData{j,5} = sprintf('%.6f', T.absDiff_H(idx));
        tableData{j,6} = sprintf('%.2f', T.pctDiff_vs_Wheeler(idx));
    else
        % Find in extended range
        [~, idx_ext] = min(abs(alpha_ext - alpha_subset(j)));
        l_val = l_m_ext(idx_ext);
        L_ideal_val = L_ideal_H_ext(idx_ext);
        L_wheeler_val = L_wheeler_H_ext(idx_ext);
        delta_val = DeltaL_H_ext(idx_ext);
        pct_val = pctDiff_ext(idx_ext);
        
        tableData{j,1} = sprintf('%.1f', alpha_ext(idx_ext));
        tableData{j,2} = sprintf('%.4f', l_val);
        tableData{j,3} = sprintf('%.6f', L_ideal_val);
        tableData{j,4} = sprintf('%.6f', L_wheeler_val);
        tableData{j,5} = sprintf('%.6f', delta_val);
        tableData{j,6} = sprintf('%.2f', pct_val);
    end
end


formalT = FormalTable(tableHeaders, tableData);
formalT.Style = {Border('solid'), ColSep('solid'), RowSep('solid'), Width('100%')};
formalT.TableEntriesStyle = {FontSize('11pt'), HAlign('center')};
formalT.Header.Style = {Bold, BackgroundColor('lightblue'), FontSize('12pt')};
add(ch1, formalT);
add(rpt, ch1);

% Chapter 2: Inductance vs Aspect Ratio (on its own page with graph)
ch2 = Chapter('Title', 'Inductance vs Aspect Ratio');
add(ch2, Paragraph('The following plot shows how inductance decreases as the aspect ratio l/r increases for both the ideal long-solenoid approximation and the Wheeler finite-length correction formula.'));
img1 = Image('temp_fig1.png');
img1.Width = '6in';
img1.Height = '4in';
add(ch2, img1);
add(rpt, ch2);

% Chapter 3: Percent Difference - Standard Range (on its own page with graph)
ch3 = Chapter('Title', 'Percent Difference Analysis - Standard Range');
add(ch3, Paragraph('The percent difference plot shows that the Wheeler formula predicts lower inductance values, with the largest discrepancy at low aspect ratios. The analysis covers aspect ratios from 0.5 to 30. The 5% crossover denotes the alpha for which the percent difference falls below 5%.'));
img2 = Image('temp_fig2.png');
img2.Width = '6in';
img2.Height = '4in';
add(ch3, img2);
add(rpt, ch3);

% Chapter 4: Percent Difference - Extended Range (on its own page with graph)
ch4 = Chapter('Title', 'Percent Difference - Extended Range');
if ~isempty(idx_1pct_ext)
    add(ch4, Paragraph(sprintf('The percent difference plot can be extended for larger α values (α = 0.5 to 150) to show the 1%% crossover occurs at α = %.2f. Beyond this point, the long-solenoid approximation is within 1%% of the Wheeler formula, indicating excellent agreement between the two models at high aspect ratios.', alpha_1pct_ext)));
else
    add(ch4, Paragraph('The percent difference plot can be extended for larger α values to show when the long-solenoid approximation is within 1% of the Wheeler formula'));
end
img3 = Image('temp_fig3.png');
img3.Width = '6in';
img3.Height = '4in';
add(ch4, img3);
add(rpt, ch4);

% Chapter 5: Conclusions (on its own page)
ch5 = Chapter('Title', 'Interpreting Trends');
add(ch5, Paragraph(sprintf('For a solenoid with N=%d turns and radius r=%.1f cm:', N, r_m*100)));
add(ch5, Paragraph(' '));
if ~isempty(idx_1pct_ext)
    add(ch5, Paragraph(['• ' sprintf('5%% crossover occurs at α = %.2f', alpha_5pct)]));
    add(ch5, Paragraph(' '));
    add(ch5, Paragraph(['• ' sprintf('1%% crossover occurs at α = %.2f', alpha_1pct_ext)]));
    add(ch5, Paragraph(' '));
    add(ch5, Paragraph('• The ideal model is consistently high when compared to the Wheeler correction in the short coil region. This can be seen as the ideal model overestimates the inductance for low alphas. Overestimation is due to the fact that the ideal model assumes the solenoid can have infinite length and thus ignores fringing effects of the magnetic field at the coil''s ends. Because these errors are most significant in short coils, the overestimation is highest in the short coil region.'));
    add(ch5, Paragraph(' '));
    add(ch5, Paragraph('• The long solenoid model neglects the physical effects of the fringing magnetic field at the coils terminals. The fields at the ends of the coils are not perfectly contained and fringe due to the fact that not all the turns are linked completely, whereas the ideal model assumes the flux at the ends of the coil is perfectly contained. The Wheeler correction accounts for the real world finite length effects of the solenoid, making it better than the ideal model, which assumes coils have infinite length.'));
else
    add(ch5, Paragraph(['• ' sprintf('Maximum percent difference: %.1f%% at aspect ratio %.1f', max(abs(pctDiff)), alpha(1))]));
    add(ch5, Paragraph(' '));
    add(ch5, Paragraph(['• ' sprintf('Minimum percent difference: %.1f%% at aspect ratio %.1f', min(abs(pctDiff_ext)), alpha_ext(end))]));
    add(ch5, Paragraph(' '));
    add(ch5, Paragraph('• The Wheeler formula accounts for finite-length effects'));
    add(ch5, Paragraph(' '));
    add(ch5, Paragraph('• At high aspect ratios, both formulas converge'));
end
add(rpt, ch5);

close(rpt);
rptview(rpt);
fprintf('\nReport saved: %s\n', rpt.OutputPath);

% Clean up
delete('temp_fig1.png');
delete('temp_fig2.png');
delete('temp_fig3.png');