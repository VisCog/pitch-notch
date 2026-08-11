function loglikeli = fit_funcPitchSDT_loglikeli(params, data)

pred = funcPitchSDT(params);
pred = pred * .99 + .005; 
loglikeli = sum(data.*log(pred) + (1-data).*log(1-pred)) * (-1);

end