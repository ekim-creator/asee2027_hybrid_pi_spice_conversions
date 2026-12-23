% JFET SPICE Capacitance Calculator from Small Signal Parameters
clc;
clear;

% ---- User Inputs ----
PB  = input('Enter PB (built-in potential, e.g. 1.0 SPICE Default): ');
Cgd = input('Enter Small Signal Cgd (in Farads):  ');
Cgs = input('Input Small Signal Cgs (in Farads):  ');
ro = input('Drain to Source Small Signal resistance ro (in Ohms): ');

VGS = abs(input('Enter VGS (Volts): '));
VGD = abs(input('Enter VGD (Volts): '));

ID   = input('Enter ID (A): ');
%IDSS = input('Enter IDSS (A): ');
%VA   = input('Enter VA (V): ');
%VPO  = input('Enter VPO (V): ');

% ---- Constants SPICE Defaults ----
M = 0.5;
%PB = 1.0;

% ---- SPICE Capacitance Calculations ----
CGD0 = Cgd * (1 + (abs(VGD) / PB)^M);
CGS0 = Cgs * (1 + (abs(VGS) / PB)^M);

% Early Voltage VA
%ro = VA / ID;
VA = ID * ro;

% ---- Display Results ----
fprintf('\n--- SPICE Capacitance Parameters ---\n');
fprintf('CGD = %.4e F\n', CGD0);
fprintf('CGS = %.4e F\n', CGS0);
%fprintf('gm  = %.4e S\n', gm);
fprintf('VA  = %.4e Volts\n', VA);
