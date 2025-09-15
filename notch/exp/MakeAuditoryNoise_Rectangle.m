function [noise] = MakeAuditoryNoise_Rectangle(p, low_cutoff, high_cutoff, ISOfilter)

% Time vector
t = linspace(0,p.dur,p.dur*p.Fs)';

% White noise
y = randn(size(t));

% Fourier Transform
F = complex2real(fft(y),t);

% Band-pass filter in the frequency domain
Filter = double(F.freq > low_cutoff-1 & F.freq < high_cutoff+1); 
F.amp = F.amp.*Filter;

% ISO 226
if ISOfilter
    ISOcoeff = loudWeight(F.freq,70);
    F.amp = F.amp .* (ISOcoeff);
end

% Inverse Fourier Transform:
noise = real(ifft(real2complex(F)))';

end