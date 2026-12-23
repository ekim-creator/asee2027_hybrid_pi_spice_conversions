function spiceParams = jfet_to_spice_nchannel(IDSS, VP, gm, rd, Cgs, Cgd, varargin)
%JFET_TO_SPICE_NCHANNEL Convert n-channel JFET small-signal model to SPICE parameters
%
% Inputs:
%   IDSS  - Drain current at VGS = 0 (A)
%   VP    - Pinch-off / cutoff voltage (V), typically negative for n-channel JFET
%   gm    - Transconductance at the operating point (S)
%   rd    - Drain resistance (ohm), optional; use Inf if not known
%   Cgs   - Gate-source capacitance (F)
%   Cgd   - Gate-drain capacitance (F)
%
% Optional name-value inputs:
%   'VDS'  - Drain-source voltage at operating point (V) [default = 1]
%   'VGS'  - Gate-source voltage at operating point (V) [default = 0]
%   'ro'   - Output resistance (ohm), overrides lambda if given
%   'lambda' - Channel-length modulation parameter (1/V)
%
% Output:
%   spiceParams - struct with SPICE JFET parameters

    p = inputParser;
    addParameter(p, 'VDS', 1);
    addParameter(p, 'VGS', 0);
    addParameter(p, 'ro', []);
    addParameter(p, 'lambda', []);
    parse(p, varargin{:});

    VDS = p.Results.VDS;
    VGS = p.Results.VGS;
    ro_in = p.Results.ro;
    lambda_in = p.Results.lambda;

    % Basic validation
    if IDSS <= 0
        error('IDSS must be positive.');
    end
    if Cgs < 0 || Cgd < 0
        error('Capacitances must be non-negative.');
    end

    % --- SPICE JFET core parameters ---
    % For many SPICE implementations:
    % ID = BETA * (1 - VGS/VTO)^2 * (1 + LAMBDA*VDS)
    % For n-channel JFET, VTO is usually negative.
    %
    % If only IDSS and VP are given, then:
    %   BETA = IDSS / VP^2
    %   VTO  = VP
    %
    % Note: VP should be negative for n-channel JFET.

    spiceParams = struct();

    spiceParams.BETA = IDSS / (VP^2);
    spiceParams.VTO  = VP;

    % Compute lambda or ro
    if ~isempty(lambda_in)
        spiceParams.LAMBDA = lambda_in;
        spiceParams.RO = 1 / (lambda_in * IDSS);
    elseif ~isempty(ro_in)
        spiceParams.RO = ro_in;
        spiceParams.LAMBDA = 1 / ro_in;
    elseif isfinite(rd) && rd > 0
        spiceParams.RO = rd;
        spiceParams.LAMBDA = 1 / rd;
    else
        spiceParams.RO = Inf;
        spiceParams.LAMBDA = 0;
    end

    % Small-signal capacitances
    spiceParams.CGS = Cgs;
    spiceParams.CGD = Cgd;

    % Typical gate junction leakage placeholders
    % These are often device-specific; set to defaults if unknown.
    spiceParams.IS = 1e-14;   % Saturation current (A)
    spiceParams.N  = 1.0;     % Emission coefficient

    % Thermal noise / other optional params may be added if needed
    spiceParams.RD = 0;
    spiceParams.RS = 0;

    % Store extracted gm for reference
    spiceParams.GM_extracted = gm;
    spiceParams.IDSS = IDSS;
    spiceParams.VP = VP;
    spiceParams.VGS_op = VGS;
    spiceParams.VDS_op = VDS;

    % Display a SPICE model card snippet
    fprintf('\n--- JFET SPICE Parameters ---\n');
    fprintf('.model NJFET NJF(BETA=%.6g VTO=%.6g LAMBDA=%.6g CGS=%.6g CGD=%.6g IS=%.6g N=%.3g)\n', ...
        spiceParams.BETA, spiceParams.VTO, spiceParams.LAMBDA, ...
        spiceParams.CGS, spiceParams.CGD, spiceParams.IS, spiceParams.N);

    fprintf('\nExtracted/reference values:\n');
    fprintf('  IDSS = %.6g A\n', spiceParams.IDSS);
    fprintf('  VP   = %.6g V\n', spiceParams.VP);
    fprintf('  gm   = %.6g S\n', spiceParams.GM_extracted);
    fprintf('  RO   = %.6g ohm\n', spiceParams.RO);
end
