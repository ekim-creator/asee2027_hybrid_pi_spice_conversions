% Hybrid-pi Parameter Calculator from SPICE BJT Model Inputs
% Prompts user for beta, collector current, CJC, CJE, and Early voltage.
% Computes gm, r_pi, r_o, C_pi, and C_mu.

clc; clear;

fprintf('BJT SPICE → Hybrid-π Parameter Converter\n');
fprintf('----------------------------------------\n');

% User inputs
beta = input('Enter beta (current gain): ');
IC = input('Enter collector current IC (A): ');
CJC = input('Enter CJC (collector-base junction capacitance, F): ');
CJE = input('Enter CJE (base-emitter junction capacitance, F): ');
MJE = input('Enter MJE = MJC = m : ');
psi = input('Enter psi = VJE = VJC: ');
VA = input('Enter Early voltage VA (V): ');
Vcb = input('Enter collector to base DC Voltage (V): ');
TF = input('Forward Transit Time (s):  ');

% Constants
VT = 25.85e-3;   % Thermal voltage at room temp (approx 26 mV)
%TF = 301e-12;
TR = 100e-9;

% Hybrid-pi calculations
gm = IC / VT;            % Transconductance
r_pi = beta / gm;        % Base-emitter resistance
r_o = VA / IC;           % Output resistance
%C_mu = CJC;              % Collector-base capacitance
%C_pi = CJE + (beta * CJC); % Approximate diffusion + junction capacitance
Cmu = CJC / (1 + (Vcb/psi))^MJE;
Cpi = (gm*TF + 1.617)*CJE;
%Cpi = gm*TF - Cmu;


% Display results
fprintf('\nHybrid-π Small-Signal Parameters:\n');
fprintf('---------------------------------\n');
fprintf('gm   = %.4e S\n', gm);
fprintf('r_pi = %.4e Ohms\n', r_pi);
fprintf('r_o  = %.4e Ohms\n', r_o);
fprintf('Cpi = %.4e F\n', Cpi);
fprintf('Cmu = %.4e F\n', Cmu);
fprintf('\nDone.\n');
