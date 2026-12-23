    %--------------------------------------------------------------
    % GUI INPUT SECTION
    %--------------------------------------------------------------
    prompt = { ...
        'Enter β (beta):', ...
        'Enter collector current Ic (A):', ...
        'Enter Cπ (F):', ...
        'Enter Cμ (F):' ...
        'Enter Vcb (V):'...
        'Enter VJE (V):'...
        'Enter MJE:'...
        };
    dlgtitle = 'Hybrid-π to SPICE BJT Parameter Converter';
    dims = [1 50];
    definput = {'100','1e-3','10e-12','2e-12','5.0','0.75','0.33'};
    
    answer = inputdlg(prompt, dlgtitle, dims, definput);
    if isempty(answer)
        return; % user cancelled
    end
    
    % Extract user inputs2doubl
    beta = str2double(answer{1});
    Ic   = str2double(answer{2});
    Cpi  = str2double(answer{3});
    Cmu  = str2double(answer{4});
    Vcb  = str2double(answer{5});
    VJE  = str2double(answer{6});   %VJE = VJC = psi
    MJE  = str2double(answer{7});   %MJE = MJC = m
    
    %--------------------------------------------------------------
    % COMPUTATION SECTION
    %--------------------------------------------------------------
    % Thermal voltage at room temperature
    Vt = 25.85e-3;  % 25.85 mV
    
    % Set VJE = VJC = psi = 0.75
    psi = VJE;

    % Set MJE = MJC = m = 0.33
    %MJE = 0.33;

    % Transconductance
    gm = Ic / Vt;
    
    % Base resistance (small-signal)
    r_pi = beta / gm;
    
    % SPICE small-signal equivalents:

    TF  = Cpi / gm;
    TR  = Cmu / gm;
    %TF = 301e-12;
    
    CJC = Cmu * (1 + (Vcb/psi))^MJE;
    %CJE = (Cpi - (gm*TF))/1.617;
    %CJE = (Cpi - gm*TF)/2.;
    CJE = Cpi/(gm*TF+1.617);


    %--------------------------------------------------------------
    % BUILD SPICE MODEL STRING
    %--------------------------------------------------------------
    modelStr = sprintf([ ...
       '.MODEL MyBJT NPN ( \n' ...
        '    BF=%.4g\n' ...
        '    IS=1e-15\n' ...
        '    CJE=%.4g\n' ...
        '    CJC=%.4g\n' ...
        '    TF=%.4g\n' ...
        '    TR=%.4g\n' ...
        '    RB=%.4g\n' ...
        ')'], ...
        beta, CJE, CJC, TF, TR, r_pi);
    
    %--------------------------------------------------------------
    % DISPLAY RESULTS
    %--------------------------------------------------------------
    msg = sprintf([ ...
        'Computed SPICE Parameters:\n\n' ...
        'gm  = %.4g S\n' ...
        'rπ  = %.4g Ω\n' ...
        'CJE = %.4g F\n' ...
        'CJC = %.4g F\n' ...
        'TF  = %.4g s\n' ...
        'TR  = %.4g s\n\n' ...
        'SPICE Model:\n%s'], ...
        gm, r_pi, CJE, CJC, TF, TR, modelStr);
    
    msgbox(msg, 'SPICE Model Output', 'help');

