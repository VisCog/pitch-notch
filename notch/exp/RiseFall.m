function [envelope] = RiseFall(p, n_total_samples, rise_fall_dur)

% time vectors
n_RF_samples = rise_fall_dur*p.Fs;

t = 0:n_RF_samples-1;

% determine rise and fall rate
filter_min = 0; 
filter_max = 1; 

rate = abs(filter_max - filter_min) / n_RF_samples; 

% create an envelope
envelope = ones(1,n_total_samples); 
rise = t.*rate;
fall = fliplr(rise);
envelope(1:n_RF_samples) = rise; 
envelope(n_total_samples-n_RF_samples+1:end) = fall;


end