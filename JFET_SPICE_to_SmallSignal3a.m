% JFET Small-Signal Capacitance Calculator from SPICE Parameters
clc;
clear;

% ---- User Inputs ----
PB  = input('Enter PB (built-in potential, e.g. 1.0 SPICE Default): ');
CGD0 = input('Enter zero-bias CGD (in Farads): ');
CGS0 = input('Enter zero-bias CGS (in Farads): ');

VGS = abs(input('Enter VGS (Volts): '));
VGD = abs(input('Enter VGD (Volts): '));

ID   = input('Enter ID (A): ');
IDSS = input('Enter IDSS (A): ');
LAMBDA = input('Enter LAMBDA (V): ');
VPO  = input('Enter VTO (V): ');

% ---- Constants ----
M = 0.5;

% ---- Capacitance Calculations ----
Cgd = CGD0 / (1 + (abs(VGD) / PB)^M);
Cgs = CGS0 / (1 + (abs(VGS) / PB)^M);

% ---- Optional Small-Signal Parameters ----
% Transconductance (gm) using Shockley equation
%gm = (2 * ID) / (VGS - VPO);

% Output resistance (ro)
ro = 1/ (LAMBDA * ID);

% ---- Display Results ----
fprintf('\n--- Small-Signal Parameters ---\n');
fprintf('Cgd = %.4e F\n', Cgd);
fprintf('Cgs = %.4e F\n', Cgs);
%fprintf('gm  = %.4e S\n', gm);
fprintf('ro  = %.4e Ohms\n', ro);
