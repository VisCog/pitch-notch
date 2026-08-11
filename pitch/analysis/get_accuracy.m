clear all;
close all;

id_cond = 2;
id_resp = 5;

% select block
block_start = 1;
block_end = 3;

% paths
paths.main = fullfile('/Users', 'woonjupark');
paths.remote = fullfile(paths.main, 'Library', 'CloudStorage', 'Dropbox', 'WoonJuPark', 'Projects', 'active', 'pitch-notch');
paths.data = fullfile(paths.remote, 'pitch', 'data', 'pitch');
paths.local = fullfile(paths.main, 'Documents', 'code', 'pitch-notch');
paths.subjects = fullfile(paths.local, 'subjects');

% load subjects
addpath(paths.subjects);
subjects_tone;

for which_group = 1:2
    
    if which_group == 1
        nsub = length(EBid);
    elseif which_group == 2
        nsub = length(SCid);
    end
    
    for which_subject = 1:nsub
        
        if which_group == 1
            subid = EBid{which_subject};
        elseif which_group == 2
            subid = SCid{which_subject};
        end

        fname = fullfile(paths.data, [subid, '_Gougoux2004_1.mat']);
        load(fname);
        
        emat = emat(1+(block_start-1)*72:72+(block_end-1)*72,:);
        conds = unique(emat(:,id_cond));

        for i = 1:length(conds)

            doi = emat(emat(:,id_cond)==conds(i),:);

            ntrials = length(doi);
            ncorrect = sum(doi(:,id_resp));

            pcorrect = ncorrect/ntrials;

            condcorrect{which_group}(which_subject,i) = pcorrect;

        end

    end
        
end


