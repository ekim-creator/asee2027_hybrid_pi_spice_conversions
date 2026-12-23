% Enhancement MOSFET SPICE Parameter to Small-Signal Model Converter
% Prompts user for SPICE parameters and DC bias values.

clear; clc;

fprintf('Enhancement MOSFET SPICE-to-Small-Signal Converter\n');
fprintf('--------------------------------------------------\n\n');

%% User input: SPICE parameters
VAF = input('Enter VAF, Early voltage [V]: ');
Cgs = input('Enter Cgs [F]: ');
Cgd = input('Enter Cgd [F]: ');
VTO = input('Enter VTO, threshold voltage [V]: ');
KP  = input('Enter KP, transconductance parameter [A/V^2]: ');
M   = input('Enter M, junction grading coefficient: ');
Vj  = input('Enter Vj, junction potential [V]: ');
Tt  = input('Enter Tt, transit time [s]: ');

%% User input: operating point
fprintf('\nEnter the DC operating point:\n');
VGS = input('Enter VGS [V]: ');
VDS = input('Enter VDS [V]: ');
WoverL = input('Enter W/L ratio, use 1 if KP already includes geometry: ');

%% Calculations
VOV = VGS - VTO;      % overdrive voltage

if VOV <= 0
    fprintf('\nMOSFET is below threshold or OFF.\n');
    
    ID = 0;
    gm = 0;
    lambda = 0;
    ro = Inf;
    Av = 0;
    Ctt = 0;
    Cgs_total = Cgs;
    Cin_miller = Cgs + Cgd;

else
    lambda = 1 / VAF;

    % Saturation-region drain current
    ID = 0.5 * KP * WoverL * VOV^2 * (1 + VDS / VAF);

    % Small-signal transconductance
    gm = KP * WoverL * VOV * (1 + VDS / VAF);

    % Small-signal output resistance
    ro = 1 / (lambda * ID);

    % Approximate intrinsic voltage gain
    Av = -gm * ro;

    % Transit-time capacitance estimate
    Ctt = gm * Tt;

    % Effective gate-source capacitance
    Cgs_total = Cgs + Ctt;

    % Miller input capacitance estimate
    Cin_miller = Cgs_total + Cgd * (1 - Av);
end

%% Capacitance calculations
Ciss = Cgs + Cgd;
Crss = Cgd;
Coss = Cgd;

% Junction capacitance voltage-dependence example
VR = VDS;
Cj_factor = 1 / (1 + VR / Vj)^M;

%% Display results
fprintf('\nSmall-Signal Model Parameters\n');
fprintf('-----------------------------\n');
fprintf('Overdrive voltage, VOV        = %.6g V\n', VOV);
fprintf('Drain current, ID             = %.6g A\n', ID);
fprintf('Transconductance, gm          = %.6g S\n', gm);
fprintf('Channel modulation, lambda    = %.6g 1/V\n', lambda);
fprintf('Output resistance, ro         = %.6g ohms\n', ro);
fprintf('Intrinsic gain, Av = -gm ro   = %.6g V/V\n', Av);

fprintf('\nCapacitance Parameters\n');
fprintf('----------------------\n');
fprintf('Cgs                         = %.6g F\n', Cgs);
fprintf('Cgd                         = %.6g F\n', Cgd);
fprintf('Ciss = Cgs + Cgd            = %.6g F\n', Ciss);
fprintf('Crss = Cgd                  = %.6g F\n', Crss);
fprintf('Coss approx. = Cgd          = %.6g F\n', Coss);
fprintf('Transit capacitance gm*Tt   = %.6g F\n', Ctt);
fprintf('Effective Cgs total         = %.6g F\n', Cgs_total);
fprintf('Miller input capacitance    = %.6g F\n', Cin_miller);

fprintf('\nJunction-Capacitance Factor\n');
fprintf('---------------------------\n');
fprintf('Using VR = VDS = %.6g V\n', VR);
fprintf('Cj(VR)/Cj0 = 1/(1 + VR/Vj)^M = %.6g\n', Cj_factor);

fprintf('\nDone.\n');