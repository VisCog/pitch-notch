clear all;
close all;

%% paths

paths.main = fullfile('/Users', 'woonjupark');
paths.remote = fullfile(paths.main, 'Library', 'CloudStorage', 'Dropbox', 'WoonJuPark', 'Projects');
paths.data = fullfile(paths.remote, 'active', 'pitch-notch', 'pitch', 'data', 'pitch');
paths.table = fullfile(paths.remote, 'active', 'pitch-notch', 'pitch', 'table');
paths.local = fullfile(paths.main, 'Documents', 'code', 'pitch-notch');
paths.subjects = fullfile(paths.local, 'subjects');

%% load

% load model params
data = csvread(fullfile(paths.table, 'FreqModel.csv'),1,3);
sdmat = data(:,2);
noiseFacmat = data(:,3); 
musicmat = data(:,1);

% load accuracy 
load(fullfile(paths.data, 'PitchAccuracy.mat'));
pcorrect = [condcorrect{1}; condcorrect{2}];

% load subject ids
addpath(paths.subjects);
subjects_tone;
subid = [EBid SCid];

%% settings

% freq differences (for model)
defaultoctave = 1; %1/8
freqdiff1 = [1/2 1/4 1/8 1/16]*defaultoctave;
freqdiff2 = ones(size(freqdiff1))*defaultoctave;
freqdiff = [defaultoctave freqdiff1 freqdiff2];
freqdiff = 1 .* 2.^freqdiff;

% durations (for model)
defaultdur = 1; % 333 ms
dur1 = [1/2 1/4 1/8 1/16]*defaultdur;
dur2 = ones(size(dur1))*defaultdur;
dur = [defaultdur dur2 dur1];

% condmat (actual values)
cond1 = dur * 333; 
cond2 = log2(freqdiff) * 1/8;

%% predictions

csvtable = table();

for which_sub = 1:length(subid)
    
    % subid
    this_subject = subid(which_sub);

    % group
    if contains(this_subject, 'EB') 
        group = {'EB'};
    elseif contains(this_subject, 'NS')
        group = {'SC'};
    end

    % get params
    predparams.sd = sdmat(which_sub,1);
    predparams.noiseFac = noiseFacmat(which_sub,1); 
    predparams.freqdiff = freqdiff;
    predparams.dur = dur;
    
    % get predictions
    pred_prob_cor = funcPitchSDT(predparams);
   
    % actual p correct 
    doi_pcorrect = pcorrect(which_sub,:);

    % correlation
    rho(which_sub) = corr(doi_pcorrect', pred_prob_cor');

    % result
    nr = size(cond1,2);
    cols = {'sub', 'group', 'dur', 'freq', 'pcorrect', 'pred'};
    result = table(repmat(this_subject, nr, 1), repmat(group, nr, 1), cond1', cond2', doi_pcorrect', pred_prob_cor', ...
        'VariableNames', cols);
    csvtable = [csvtable; result];

end

mean(rho(1:9))
std(rho(1:9))
mean(rho(10:end))
std(rho(10:end))

%% save

fn_save = fullfile(paths.table, 'gof.csv'); 
writetable(csvtable, fn_save, 'WriteVariableNames', true);
