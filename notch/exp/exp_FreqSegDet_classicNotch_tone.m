% < Frequency segregation - detection with stationary stimuli >
% Stimulus: Target frequency band (middle) with Mask bands (high and low)
% Task: target in the 1st or 2nd interval? 
% Staircase method
% Manipulate notch width following Patterson (1976)

% Participants will hear two noise sounds. One of the noise sounds will contain the target (=beep). 
% Task is to indicate whether the first or the second noise contained the target. 
% Using 1 or 2 keys on the number pad. 
% There is feedback when they get it correct. 

% Practice has 80 trials. The goal of the practice is to decide the 'begin
% values' for the main sessions. 

clear all;
close all;

t1 = GetSecs;

%% --- Basic Settings

rand('seed', sum(100 * clock));
ListenChar(2);

% ----- Change these!
id = 'subid';
main = 0; % 0: 10 trials of target / 1: practice / 2 & 3 30main 
% -----

if main < 2
    beginvalue = dB2factor([-5 -8 -10 -30 -40]);
elseif main > 1 
   beginvalue = dB2factor([-22.3711  -27.3651  -23.3830  -37.9171  -45.3372]);
end

feedback = 1;

fname = strcat(id, '_FreqSegDet_tone_staircase_',num2str(main),'.mat');
IsExist = exist(fname,'file');
if IsExist ~= 0
    ListenChar(1);
    error('data file name exists')
end

%% --- Exp Design

% conditions and trials
notch_width = [0 0.1 0.25 0.63 1.6];
n_notchlevels = length(notch_width);

% staircase settings 
if main < 2
    nsc = 1;
    ntrials = 16; % per staircase
    updown = [1 1; 1 1];
elseif main >= 2
    nsc = 2;
    ntrials = [48 48]; % per staircase
    updown = [1 3; 1 3];
end

logstepsize1 = log10(dB2factor(3)); 
logstepsize2 = log10(dB2factor(1));

for level = 1:n_notchlevels
    for s = 1:nsc
        % sc = staircase('create', [up down], [min max], nTrials, nReversals, linStep);
        sc(level,s) = staircase('create', updown(s,:), [0.001 100], ntrials(s));
        sc(level,s).stimVal = beginvalue(level);
        sc(level,s).step = [logstepsize1 logstepsize1];
    end
end

% make emat
cond_sc = [];
for s = 1:nsc
    cond_sc = [cond_sc; ones(ntrials(s),1)*s];
end
cond_notch = [];
for i_notch = 1:n_notchlevels
    cond_notch = [cond_notch; ones(length(cond_sc),1)*notch_width(i_notch)];
end
emat = [cond_notch repmat(cond_sc,n_notchlevels,1)];

[eseq, emat] = randseq(emat);
saveindex = size(emat,2) + 1;

% params for break
total_trials = size(emat,1);
trialsperblock = 80; 
breakdur = 60;
    
% keyboard settings 
keyboardnum = -3;
ApplyKbFilter;

%% --- Stimulus Settings

% trajectory
depth       = 10;  % meter

% auditory parameters
p.Fs        = 44100;
p.dur       = 0.6;   % duration of sound (sec) 0.6

p.doppler   = 1;
p.itd       = 1;
p.ild       = 1; 
p.inverseSquareLaw = 1;

% target parameters 
p_target = p;
p_target.dur = 0.3;

t = p.Fs * p.dur; 
t_target = p_target.Fs * p_target.dur;
rise_fall_dur = 0.1; % rise and fall time (sec)

% frequency
% cutoffs should be > 20 Hz & < 12500 Hz due to ISO 226 limitations
% < 1000: ITD / 1000-1500: transition / > 1500: ILD
target_center = 1200; % 800 1200 1800
low_cutoff = round(1/4*target_center);
high_cutoff = round(4*target_center);

p_target.Fc = target_center;

% amplitude
ISOfilter = 0; % 0 or 1 
    
%% --- Audio Settings

nrchannels = 2;

% Perform basic initialization of the sound driver
InitializePsychSound;
pahandle = PsychPortAudio('Open', [], [], 0, p.Fs, nrchannels);

%% --- Experiment

if ~main
    eseq = eseq(1:10);
end

if main > 0
    Snd('Play',sin((1:1000)/4));
    WaitSecs(.5)
    Snd('Play',sin((1:1000)/4));
    WaitSecs(.5)
    Snd('Play',sin((1:1000)/4));

    disp('press any key to begin - subject');
    KbWait(keyboardnum,3);
    WaitSecs(0.5);
end

for seq = eseq
    
    which_width = emat(seq,2);
    which_sc = emat(seq,3);
    which_interval = round(rand(1)) + 1;
    which_trial = emat(seq,1);

    % define trajectory 
    x = zeros(t,1);
    y = zeros(t,1) + depth;
    x_target = zeros(t_target,1);
    y_target = zeros(t_target,1) + depth;
    
    % determine frequency cutoffs
    target_cutoff = GetFreqCutoff(target_center,0.7);
    temp = GetFreqCutoff(target_center,which_width);
    mask1_cutoff = [low_cutoff temp(1)];
    mask2_cutoff = [temp(2) high_cutoff];
    
    % create target
    s = MakePureTone(p_target);
    
    % create masks 
    m1 = MakeAuditoryNoise_Rectangle(p, mask1_cutoff(1)-1, mask1_cutoff(2), ISOfilter)';
    m2 = MakeAuditoryNoise_Rectangle(p, mask2_cutoff(1), mask2_cutoff(2), ISOfilter)';
    
    % remove zero frequency component
    m1 = m1 - mean(m1);
    m2 = m2 - mean(m2);
    
    % put the sound on trajectory
    [yy_t,p_target] = auditoryCueIntegrator(x_target,y_target,s,p_target);
    [yy_m1,p] = auditoryCueIntegrator(x,y,m1,p);
    [yy_m2,p] = auditoryCueIntegrator(x,y,m2,p);
    
    % rise fall time 
    t_envelope = RiseFall(p_target, length(yy_t), rise_fall_dur);
    yy_t = yy_t .* repmat(t_envelope',1,2);
    envelope = RiseFall(p, length(yy_m1), rise_fall_dur);
    yy_m1 = yy_m1 .* repmat(envelope',1,2);
    yy_m2 = yy_m2 .* repmat(envelope',1,2);
    
    % adjust signal amplitude based on sc suggestion
    notch_id = find(notch_width==which_width);
    target_amplitude = sc(notch_id,which_sc).stimVal;
    if main > 0
        yy_t = yy_t .* target_amplitude; 
    end
    
    % place target in the center of masks in time 
    yy_t_centered = zeros(size(yy_m1,1),size(yy_m1,2));
    center_id = round((length(yy_m1) - length(yy_t))/2) + 1;
    yy_t_centered(center_id:center_id+length(yy_t)-1,:) = yy_t;
    
    % combine 
    if main == 0 % target only 
        
        yy = yy_t_centered;

        % raise overall loudness
        yy = yy * 30;

        % play 
        disp('target');
        PsychPortAudio('FillBuffer', pahandle, yy');
        PsychPortAudio('Start', pahandle, 1, 0, 1);
    
    elseif main > 0 % two intervals 
        
        notchcoeff = [1 1 dB2factor(1) dB2factor(4) dB2factor(5)];
        masks = (yy_m1 + yy_m2) * notchcoeff(notch_width==which_width); 
        if which_interval == 1
            yy1 = (yy_t_centered + masks);
            yy2 = masks;
        elseif which_interval == 2
            yy1 = masks;
            yy2 = (yy_t_centered + masks);
        end

        % raise overall loudness
        yy1 = yy1 .* 30;
        yy2 = yy2 .* 30;

        % play 
        disp(['trial ', num2str(which_trial)]);
        
        % interval 1
        PsychPortAudio('FillBuffer', pahandle, yy1');
        PsychPortAudio('Start', pahandle, 1, 0, 1);
        
        % blank
        WaitSecs(0.3+p.dur);
        
        % interval 2
        PsychPortAudio('FillBuffer', pahandle, yy2');
        PsychPortAudio('Start', pahandle, 1, 0, 1);
        
    end
    
    WaitSecs(p.dur);
    
    % response
    if main > 0
        [result,endSecs] = get_response_num(which_interval,keyboardnum);
        if feedback == 1
            if result == 1
                beep = MakeBeep(1000,0.02);
                Snd('Play',beep*0.6,p.Fs);
                disp('correct');
            else
                disp('incorrect');
            end
        end
    elseif main == 0
        GetChar;
        result = 99;
    end
        
    WaitSecs(0.6);
    
    % record
    emat(seq, saveindex) = which_interval;
    emat(seq, saveindex+1) = target_amplitude;
    emat(seq, saveindex+2) = factor2dB(target_amplitude);
    emat(seq, saveindex+3) = result;
    
    if main > 0
        sc(notch_id,which_sc) = staircase('update', sc(notch_id,which_sc), result);
        if sum(~isnan(sc(notch_id,which_sc).reversal)) > 2
            sc(notch_id,which_sc).step = [logstepsize2 logstepsize2];
        else
            sc(notch_id,which_sc).step = [logstepsize1 logstepsize1];
        end
    end
    
    % break
    if rem(which_trial,trialsperblock)==0 && which_trial ~=total_trials 

        % break begin signal
        Snd('Play',sin((1:1000)/20));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/20));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/20));
        
        % break countdown
        disp('break');
        WaitSecs(breakdur);
        
        % break end signal
        Snd('Play',sin((1:1000)/4));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/4));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/4));
        
        disp('press any key to begin');
        KbWait(keyboardnum,3);
        WaitSecs(0.5);

    end
    
end

% save
if main > 0
    emat = sortrows(emat);
    dirname = strcat('@data');
    if isdir(dirname) == 0
        mkdir(dirname);
    end
    
    cd(dirname);
    save(fname, 'emat','sc');
    cd ..
end

Screen('CloseAll');
PsychPortAudio('Close', pahandle);
ListenChar(1);
ShowCursor;

t2 = GetSecs;
TotalTime = (t2 - t1)/60

