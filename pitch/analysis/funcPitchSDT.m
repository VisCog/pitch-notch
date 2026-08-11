function [prob_cor] = funcPitchSDT(params)

sd = params.sd;
noiseFac = params.noiseFac;
freqdiff = params.freqdiff;
dur = params.dur;

niter = 10000;

p1 = 1; 
nsamples = dur*16; 

for i = 1:length(freqdiff)
    
    p2 = freqdiff(i); 
    
    r_p1 = normpdf(p1, p1, sd);
    r_p2 = normpdf(p2, p1, sd);

    R_p1 = repmat(r_p1, nsamples(i), niter);
    R_p2 = repmat(r_p2, nsamples(i), niter); 

    R_p1 = R_p1 + noiseFac.*sqrt(R_p1).*randn(nsamples(i),niter); 
    R_p2 = R_p2 + noiseFac.*sqrt(R_p2).*randn(nsamples(i),niter);
    
    R_p1 = mean(R_p1, 1);
    R_p2 = mean(R_p2, 1);

    prob_cor(i) = sum(R_p1 > R_p2)/length(R_p2);
    
end

end