% get individual threshold for notched-noise task

clear all;
close all;

% settings
group = 2;
which_sub = 18;
plotind = 1; 

% paths
paths.main = fullfile('/Users', 'wpark78');
paths.remote = fullfile(paths.main, 'Dropbox', 'WoonJuPark', 'Projects', 'active', 'pitch-notch');
paths.data = fullfile(paths.remote, 'notch', 'data', 'data_tone');
paths.psignifit = fullfile(paths.main, 'Documents', 'code', 'tools', 'psignifit');
paths.local = fullfile(paths.main, 'Documents', 'code', 'pitch-notch');
paths.subjects = fullfile(paths.local, 'subjects');
addpath(paths.psignifit);
addpath(paths.subjects);

% load subjects
subjects_tone;

for which_sess = 2:3
        
    for which_notch = 1:5
        
        if group == 1
            id = EBid;
        elseif group == 2
            id = SCid;
        end
        
        fname = strcat(id{which_sub}, '_FreqSegDet_tone_staircase_',num2str(which_sess),'.mat');
        fullfname = fullfile(paths.data, fname);
        pcorrect = psignifit_datastruct(fullfname, which_notch);
        
        for which_sc = 1:2
            
            data = pcorrect{which_sc};
            prior_min = min(data(:,1))/3;
            prior_max = max(data(:,1))*3;
            
            % psignifit options
            options                 = struct;
            options.sigmoidName     = 'weibull';
            options.expType         = '2AFC';
            
            % adjust prior to be broad 
            options.stimulusRange   = [prior_min, prior_max];
            
            % fit
            result = psignifit(data,options);
            
            threshold = getThreshold(result, .79);
            slope = result.Fit(2);
            lapse = result.Fit(3);
            
            if plotind
                figure(1);
                subplot(5,4,which_sc+(which_sess-2)*2+(which_notch-1)*4);
                plotPsych(result);
            end

            threshold = mag2db(threshold) + 60;
            slopes(which_sc+(which_sess-2)*2, which_notch) = slope;
            thresholds(which_sc+(which_sess-2)*2, which_notch) = threshold;
            lapses(which_sc+(which_sess-2)*2, which_notch) = lapse;
            
        end
    end
end

if plotind
    notchwidths = [0;0.1;0.25;0.63;1.6];
    xs = notchwidths';
    figure(2); hold on;
    [stats,errors] = get_plotstats(thresholds(:,1:5));
    errorbar(xs, stats.avg, stats.sem, stats.sem, 'b'); hold on;
    axis([0 1.6 0 50]);
end

copythese = [mean(thresholds), mean(slopes), mean(lapses)];