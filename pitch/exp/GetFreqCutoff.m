function [cutoffs] = GetFreqCutoff(centerFreq, prop)


width = round(prop*centerFreq);

a = round((4*centerFreq^2 + width^2)^(1/2)/2 - width/2);
% - (4*centerFreq^2 + width^2)^(1/2)/2 - width/2
b = a + width; 

cutoffs = [a b];


end