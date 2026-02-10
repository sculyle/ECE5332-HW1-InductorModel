%% HW: Inductor Modeling & Simulation (Solenoid)
% Compare long-solenoid approximation vs Wheeler correction
% Sweep aspect ratio alpha = l / r

clear; clc; close all;

%% ----------------------- USER PARAMETERS -----------------------
N = 200;              % turns
r_m = 0.02;           % radius in meters (2.0 cm)  [Setup A default]
% alpha = [0.5 1 2 3 5 8 10 15 20 30];   % aspect ratio sweep l/r

% Optional: choose a denser sweep for smoother curves
alpha = linspace(0.5, 30, 300);

mu0 = 4*pi*1e-7;      % H/m
in_per_m = 39.37007874015748; % exact-ish conversion


%% ----------------------- GEOMETRY SWEEP -----------------------
l_m = alpha .* r_m;              % length in meters
A = pi * r_m^2;                  % cross-sectional area (m^2)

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

%% ----------------------- ERROR METRICS -----------------------
DeltaL_H = abs(L_wheeler_H - L_ideal_H);
pctDiff  = 100 * (L_ideal_H - L_wheeler_H) ./ L_wheeler_H;  % signed percent diff

%% ----------------------- TABLE OUTPUT -----------------------
T = table(alpha(:), l_m(:), L_ideal_H(:), L_wheeler_H(:), DeltaL_H(:), pctDiff(:), ...
    'VariableNames', {'alpha_l_over_r','length_m','L_ideal_H','L_wheeler_H','absDiff_H','pctDiff_vs_Wheeler'});

disp('--- Results Table ---');
disp(T);

% Optional: save to CSV for students to include in report
% writetable(T, 'inductor_sweep_results.csv');

%% ----------------------- PLOT 1: L vs alpha -----------------------
figure;
plot(alpha, L_ideal_H, '-o', 'LineWidth', 1.5); hold on;
plot(alpha, L_wheeler_H, '-s', 'LineWidth', 1.5);
grid on;
xlabel('\alpha = \ell/r');
ylabel('Inductance L (H)');
title(sprintf('Inductance vs Aspect Ratio (N=%d, r=%.3f m)', N, r_m));
legend('Long-solenoid L_{ideal}', 'Wheeler L_{Wheeler}', 'Location', 'northeast');

%% ----------------------- PLOT 2: Percent difference vs alpha -----------------------
figure;
plot(alpha, pctDiff, '-d', 'LineWidth', 1.5);
grid on;
xlabel('\alpha = \ell/r');
ylabel('Percent Difference (%)');
title('Percent Difference: (L_{ideal} - L_{Wheeler}) / L_{Wheeler}');

% Optional: show horizontal tolerance bands (e.g., +/-5%)
hold on;
yline(5, '--', '5%'); 
yline(-5, '--', '-5%');

%% ----------------------- (OPTIONAL) PLOT SMOOTH CURVES -----------------------
% If alpha is linspace, use semilogx or more points as desired.
% semilogx(alpha, pctDiff, 'LineWidth', 1.5); grid on;
