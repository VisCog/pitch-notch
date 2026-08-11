clear all;
close all;

%% paths

paths.main = fullfile('/Users', 'wpark78');
paths.remote = fullfile(paths.main, 'Dropbox', 'WoonJuPark', 'Projects');
paths.data = fullfile(paths.remote, 'active', 'pitch-notch', 'pitch', 'data', 'pitch');
paths.tool = fullfile(paths.main, 'Documents', 'code', 'tools');
paths.UWoptim = fullfile(paths.tool, 'UWToolbox', 'UWToolbox', 'Optimization');
paths.local = fullfile(paths.main, 'Documents', 'code', 'pitch-notch');
paths.subjects = fullfile(paths.local, 'subjects');

addpath(paths.UWoptim);
addpath(paths.subjects);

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

%% grouping

subjects_tone;

data_EB = [];
for i = 1:nEB
    data_EB = [data_EB; dataAll{i}];
end
data_SC = [];
for i = 1:length(SCid)
    data_SC = [data_SC; dataAll{i+nEB}];
end

%% SC fit 

% starting params
start_sd = 0.1; 
start_noiseFac = 4; 

% assign freqdiff and dur values 
freqdiffmat = freqdiff(data_SC(:,2));
durmat = dur(data_SC(:,2));

% get labels (correct/incorrect)
ys = data_SC(:,5)';

% parameter setting
params.freqdiff = freqdiffmat;
params.dur = durmat;
params.sd = start_sd; 
params.noiseFac = start_noiseFac; 
freeList = {'sd', 'noiseFac'};

 % fit
[params,err] = fit('fit_funcPitchSDT_loglikeli', params, freeList, ys);
results_SC = [params.sd params.noiseFac err];

%% EB fit 

% starting params
start_sd = 0.14; 
start_noiseFac = 1.6; 

% assign freqdiff and dur values 
freqdiffmat = freqdiff(data_EB(:,2));
durmat = dur(data_EB(:,2));

% get labels (correct/incorrect)
ys = data_EB(:,5)';

% fit - full model
params.freqdiff = freqdiffmat;
params.dur = durmat;
params.sd = start_sd; 
params.noiseFac = start_noiseFac; 
freeList = {'sd', 'noiseFac'};

[params,err] = fit('fit_funcPitchSDT_loglikeli', params, freeList, ys);
results_EB_full = [params.sd params.noiseFac err];

% fit - reduced model - noise
start_noiseFac = 2.45; 
params.freqdiff = freqdiffmat;
params.dur = durmat;
params.sd = results_SC(1); 
params.noiseFac = start_noiseFac; 
freeList = {'noiseFac'};

[params,err] = fit('fit_funcPitchSDT_loglikeli', params, freeList, ys);
results_EB_noise = [params.sd params.noiseFac err];

% fit - reduced model - sd
start_sd = 0.07; 
params.freqdiff = freqdiffmat;
params.dur = durmat;
params.sd = start_sd;
params.noiseFac = results_SC(2); 
freeList = {'sd'};

[params,err] = fit('fit_funcPitchSDT_loglikeli', params, freeList, ys);
results_EB_sd = [params.sd params.noiseFac err];

%% likelihood (pooled across participants)

LL_full = -(results_SC(3) + results_EB_full(3));
LL_red_nfix = -(results_SC(3) + results_EB_sd(3));
LL_red_tfix = -(results_SC(3) + results_EB_noise(3));

df_nfix = 1; 
df_tfix = 1; 
k_full = 4;
k_red_nfix = 3; 
k_red_tfix = 3; 

%% LRT

LRT_tfix = 2 * (LL_full - LL_red_tfix);
LRT_nfix = 2 * (LL_full - LL_red_nfix);

p_tfix   = 1 - chi2cdf(LRT_tfix, df_tfix);
p_nfix   = 1 - chi2cdf(LRT_nfix, df_nfix);

fprintf('=== Pooled LRTs ===\n');
fprintf('Tuning fixed:  Δ-2LL = %.3f, χ2(%d) p = %.4f\n', LRT_tfix, df_tfix, p_tfix);
fprintf('Noise fixed:   Δ-2LL = %.3f, χ2(%d) p = %.4f\n', LRT_nfix, df_nfix, p_nfix);

%% AIC (smaller is better)
AIC_full     = 2*k_full     - 2*LL_full;
AIC_red_tfix = 2*k_red_tfix - 2*LL_red_tfix;
AIC_red_nfix = 2*k_red_nfix - 2*LL_red_nfix;

fprintf('\n=== AIC Summary ===\n');
fprintf('Full:       AIC = %.2f\n', AIC_full);
fprintf('Tuning fixed:  AIC = %.2f  (Δ=%.2f vs Full)\n', AIC_red_tfix, AIC_red_tfix - AIC_full);
fprintf('Noise fixed:   AIC = %.2f  (Δ=%.2f vs Full)\n', AIC_red_nfix, AIC_red_nfix - AIC_full);