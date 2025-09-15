
% Pitch discrimination experiment by Gougoux et al 2004 Nature
% Also used in Watkins et al 2013 JNeurosci
% 
% Partcipants will hear two sounds 
% Task is to indicate whether the second sound is higher (rising)
% or lower in pitch (falling) than the first sound. 
% Using up (rising) and down (falling) arrow keys

% There are 72 trials in a block. We'll do 3 blocks total. 
% There are forced 30 second breaks in between the blocks. 
% It will take about 10 minutes. 

clear all;
close all;

t1 = GetSecs;

%% Basic Settings

rand('seed', sum(100 * clock));
ListenChar(2);

% --- Change this!!
id = 'subid';
% -----

stimType = 1; % 1: pure tone / 2: noise (we don't do 2)
fname = strcat(id, '_Gougoux2004_', num2str(stimType), '.mat');

IsExist = exist(fname,'file');
if IsExist ~= 0
    ListenChar(1);
    error('data file name exists')
end

%% Exp Design

nrepeat         = 3;

if stimType == 1
    defaultdur      = 333; % ms
    defaultoctave   = 1/8; % octave
    durmat          = [1/2 1/4 1/8 1/16]*defaultdur;
    octavemat       = [1/2 1/4 1/8 1/16]*defaultoctave;
    reffreq         = 2.^(linspace(log2(500),log2(1200),4));
elseif stimType == 2
    defaultdur      = 333; % ms
    defaultoctave   = 1/8; % octave
    durmat          = [1/2 1/3 1/4 1/6]*defaultdur;
    octavemat       = [1/2 1/4 1/8 1/16]*defaultoctave;
    reffreq         = 2.^(linspace(log2(500),log2(1200),4));
end

cond1 = [defaultdur; ones(length(durmat),1)*defaultdur; durmat']; 
cond2 = [defaultoctave; octavemat'; ones(length(octavemat),1)*defaultoctave];
cond2 = cond2*1200; % convert to cents

condmat = [cond1 cond2];

nconds = size(condmat,1);
ndirs = 2;

emat = expmat(1:nconds, 1:ndirs, reffreq);

ntrials_per_block = size(emat,1);

emat = repmat(emat, nrepeat, 1);
[eseq, emat] = randseq(emat, ntrials_per_block);
[ex,ey] = size(emat);
saveindex = ey + 1;
total_trials = ex;

breakdur = 30;

%% Stimulus Settings

risefalldur = 0.005;
bandwidth = 0.7;

EqualLoudness = 1;
phon = 70;
noisedb = [30 30 30 30]; % need to plug in the right numbers
noisefactor = db2mag(min(noisedb) - noisedb);

%% Audio Settings

nrchannels = 2;
Fs = 44100;

InitializePsychSound; % Perform basic initialization of the sound driver
pahandle = PsychPortAudio('Open', [], [], 0, Fs, nrchannels);

%% Keyboard settings

keyboardnum = -3;
ApplyKbFilter;

%% Experiment

q = 1;

disp(['press any key to begin - block: ', num2str(q)]);
KbWait(keyboardnum,3);
WaitSecs(0.5);

for seq = eseq
    
    which_trial = emat(seq,1);
    which_cond = emat(seq,2);
    which_dur = condmat(which_cond,1)/1000;
    which_cent = condmat(which_cond,2);
    which_dir = emat(seq,3);
    which_reffreq = emat(seq,4);
    
    disp(['trial ', num2str(which_trial)]);
    
    % create reference sound
    if stimType == 1
        
        pref.Fc = which_reffreq;
        pref.Fs = Fs;
        pref.dur = which_dur;
       
        refsound = MakePureTone(pref);
        if EqualLoudness 
            coeffref = loudWeight(pref.Fc, phon);
            refsound = refsound * coeffref;
        end
        
    elseif stimType == 2
        
        ref_cutoff = GetFreqCutoff(which_reffreq,bandwidth);
        pref.Fs = Fs; 
        pref.noiseType = 'Notch';
        pref.lowCutoff = ref_cutoff(1);
        pref.highCutoff = ref_cutoff(2); 
        pref.dur = which_dur;
        
        refsound = MakeAuditoryNoise(pref); 
        if EqualLoudness
            coeffref = noisefactor(find(reffreq==which_reffreq));
            refsound = refsound * coeffref;
        end
 
    end
    
    pref.RiseFallDur = risefalldur;
    refsound = repmat(refsound,1,2);
    
    refsound = RiseFall(pref, refsound);

    % create test sound 
    if stimType == 1
        
        if which_dir == 1 % rising 
            ptest.Fc = which_reffreq * 2^(which_cent/1200); 
        elseif which_dir == 2 % falling
            ptest.Fc = which_reffreq / (2^(which_cent/1200));
        end
        ptest.Fs = Fs;
        ptest.dur = which_dur; 
        
        testsound = MakePureTone(ptest);
        if EqualLoudness 
            coefftest = loudWeight(ptest.Fc, phon);
            testsound = testsound * coefftest;
        end
        
    elseif stimType == 2
        
        if which_dir == 1
            tempfreq = which_reffreq * 2^(which_cent/1200); 
        elseif which_dir == 2
            tempfreq = which_reffreq / (2^(which_cent/1200));
        end
        test_cutoff = GetFreqCutoff(tempfreq,bandwidth);
        ptest.noiseType = 'Notch';
        ptest.lowCutoff = test_cutoff(1);
        ptest.highCutoff = test_cutoff(2);
        ptest.Fs = Fs;
        ptest.dur = which_dur;
        
        testsound = MakeAuditoryNoise(ptest);
        if EqualLoudness
            testsound = testsound * coeffref; 
        end
        
    end
    
    ptest.RiseFallDur = risefalldur;
    testsound = repmat(testsound,1,2);
    testsound = RiseFall(ptest, testsound);
    
    % play - reference 
    PsychPortAudio('FillBuffer', pahandle, refsound');
    PsychPortAudio('Start', pahandle, 1, 0, 1);
    
    % play - test 
    PsychPortAudio('FillBuffer', pahandle, testsound');
    PsychPortAudio('Start', pahandle, 1, 0, 1);
    
    % response
    [result,endSecs] = get_response_ud(which_dir,keyboardnum);
    WaitSecs(0.5);
    
    % record 
    emat(seq, saveindex) = result;
    
    % break
    if rem(which_trial,ntrials_per_block)==0 && which_trial ~=total_trials 
        
        % break begin signal
        Snd('Play',sin((1:1000)/20));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/20));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/20));
        
        disp('break');
        
        % break countdown
        WaitSecs(breakdur);
        
        % break end signal
        Snd('Play',sin((1:1000)/4));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/4));
        WaitSecs(.5)
        Snd('Play',sin((1:1000)/4));
        
        q = q + 1;
        
        disp(['press any key to begin - block: ', num2str(q)]);
        KbWait(keyboardnum,3);
        WaitSecs(0.5);

    end 
    
end

%% Save 

emat = sortrows(emat);
dirname = strcat('@data');
if isdir(dirname) == 0
    mkdir(dirname);
end

cd(dirname);
save(fname, 'emat','condmat');
cd ..

%% Finish up

PsychPortAudio('Close', pahandle);
ListenChar(1);
t2 = GetSecs;
TotalTime = (t2 - t1)/60


