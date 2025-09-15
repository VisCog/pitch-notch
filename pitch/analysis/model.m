clear all;
close all;
clc;

%% paths

paths.main = fullfile('/Users', 'woonjupark');
paths.remote = fullfile(paths.main, 'Library', 'CloudStorage', 'Dropbox', 'WoonJuPark', 'Projects');
paths.data = fullfile(paths.remote, 'active', 'pitch-notch', 'pitch', 'data', 'pitch');
paths.tool = fullfile(paths.remote, 'tools');
paths.UWoptim = fullfile(paths.tool, 'UWToolbox', 'UWToolbox', 'Optimization');
paths.local = fullfile(paths.main, 'Documents', 'code', 'pitch-notch');
paths.subjects = fullfile(paths.local, 'subjects');

addpath(paths.UWoptim);

%% load pitch data

load(fullfile(paths.data, 'PitchAll.mat'));
load(fullfile(paths.data, 'PitchAccuracy.mat'));
pcorrect = [condcorrect{1}; condcorrect{2}];

%% setup

% freq differences (x)
defaultoctave = 1; %1/8
freqdiff1 = [1/2 1/4 1/8 1/16]*defaultoctave;
freqdiff2 = ones(size(freqdiff1))*defaultoctave;
freqdiff = [defaultoctave freqdiff1 freqdiff2];
freqdiff = 1 .* 2.^freqdiff;

% durations 
defaultdur = 1; % 333 ms
dur1 = [1/2 1/4 1/8 1/16]*defaultdur;
dur2 = ones(size(dur1))*defaultdur;
dur = [defaultdur dur2 dur1];

% other variables
nEB = 9;
nSC = 18;
nsub = nEB + nSC;
order = [5 4 3 2 1 6 7 8 9]; % for plotting

%% subject

which_sub = 11; % 1:nsub

%% run

% select data
doi = dataAll{which_sub};

% assign freqdiff and dur values 
freqdiffmat = freqdiff(doi(:,2));
durmat = dur(doi(:,2));

% get labels (correct/incorrect)
ys = doi(:,5)';

sdmat = 0.235;
noiseFacmat = 1;

iter = 1;
for sd = sdmat
    
    for noiseFac = noiseFacmat
        
        % set params
        params.freqdiff = freqdiffmat;
        params.dur = durmat;
        params.sd = sd; 
        params.noiseFac = noiseFac; 
        freeList = {'sd', 'noiseFac'};

        % fit
        [params,err] = fit('fit_funcPitchSDT_loglikeli', params, freeList, ys);
        searchmat(iter,:) = [params.sd params.noiseFac err];
        
        iter = iter + 1;
        
    end
    
end

[m,id] = min(searchmat(:,3)); 
params.sd = searchmat(id,1); 
params.noiseFac = searchmat(id,2);

% prediction 
predparams.sd = params.sd;
predparams.noiseFac = params.noiseFac;
predparams.freqdiff = freqdiff; 
predparams.dur = dur;
pred_prob_cor = funcPitchSDT(predparams);
pred_prob_cor = pred_prob_cor(order);

% actual p correct 
doi_pcorrect = pcorrect(which_sub,:);
doi_pcorrect = doi_pcorrect(order);

% plot
plot(1:9, doi_pcorrect, 'ko-'); hold on;
if which_sub > nEB
    plot(1:9, pred_prob_cor, 'bo-');
else
    plot(1:9, pred_prob_cor, 'ro-');
end
legend('data', 'pred', 'Location', 'SouthEast');

k = length(freeList);
BIC = k*log(length(ys)) - 2*(err*-1);

results = [params.sd params.noiseFac err BIC];
    

