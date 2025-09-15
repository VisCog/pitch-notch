function [pcorrect] = psignifit_datastruct(fname, which_notch)
% construct data structure for psignifit toolbox

notch_id = 2;
amp_id = 5;
sc_id = 3;
corr_id = 7;

load(fname);

[~, n_sc] = size(sc);
notch_width = unique(emat(:,notch_id));
    
tempdata = emat(emat(:,notch_id)==notch_width(which_notch),:);

for j = 1:n_sc

    tempdatasc = tempdata(tempdata(:,sc_id)==j,:);
    amplitudes = unique(tempdatasc(:,amp_id));

    for k = 1:length(amplitudes)

        doi = tempdatasc(tempdatasc(:,amp_id)==amplitudes(k),:);
        ndatapoints = size(doi,1);
        temp_pcorrect = sum(doi(:,corr_id))/ndatapoints;
        temp_amp = amplitudes(k);
        pcorrect{j}(k,:) = [temp_amp temp_pcorrect ndatapoints];

    end

end


