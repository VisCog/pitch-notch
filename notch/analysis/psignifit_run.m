% run psignifit (need pcorrect data from psignifit_datastruct.m)

options                 = struct;
options.sigmoidName     = 'weibull';
options.expType         = '2AFC';

% adjust prior to be broad 
options.stimulusRange   = [prior_min, prior_max];

result = psignifit(data,options);

result.Fit;
result.conf_Intervals;

pthresh = 0.79;
[threshold,CI] = getThreshold(result,pthresh);
slope = getSlopePC(result,pthresh);