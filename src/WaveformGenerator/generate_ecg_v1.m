% generate_ecg_v1.m
% -------------------------------------------------------------------------
% Module: WaveformGenerator
% Function: FR-01 (Generate synthetic ECG signal)
% Status: Initial verification of Mathematical Strategy (Sprint 1)
% DESCRIPTION: Sum of Gaussian functions for P, QRS, and T waves (Sinus Rhythm,
% Fixed Morphology).
% -------------------------------------------------------------------------

% --- 1. Define Adjustable Parameters (FR-02 compliance) ---
Fs = 250;           % Sampling rate (Hz). Meets minimum 200 Hz requirement.
duration = 5;       % Total time duration (seconds).
HR = 75;            % Heart Rate (beats per minute).
noise_level = 0;    % Noise percentage (0-100%). Set 0 for clean signal.

% --- 2. Derived Values for Timing ---
dt = 1 / Fs;
t = 0:dt:duration-dt;                % Time vector.
beat_period = 60 / HR;              % R-R interval in seconds.

% Ensure beat centers extend one beat before and after to cover edges
first_center = floor((t(1) - beat_period)/beat_period) * beat_period;
last_center  = ceil((t(end) + beat_period)/beat_period) * beat_period;
beat_centers = first_center:beat_period:last_center;

% --- 3. Gaussian Wave Parameters (Fixed Morphology) ---
P = struct('amp', 0.10, 'delay', -0.18, 'sigma', 0.03); % P wave
Q = struct('amp', -0.08, 'delay', -0.05, 'sigma', 0.01);% Q wave
R = struct('amp', 1.00,  'delay',  0.00, 'sigma', 0.01);% R wave
S = struct('amp', -0.15, 'delay',  0.03, 'sigma', 0.01);% S wave
T = struct('amp', 0.30,  'delay',  0.30, 'sigma', 0.06);% T wave

% --- 4. Gaussian Function ---
gaussian = @(A, mu, sigma, time) A .* exp(-0.5 .* ((time - mu)./sigma).^2);

% Preallocate
ecg = zeros(size(t));

% --- 5. Implement Sinus Rhythm (Beat Tiling) ---
for bc = beat_centers
    ecg = ecg + gaussian(P.amp, bc + P.delay, P.sigma, t);
    ecg = ecg + gaussian(Q.amp, bc + Q.delay, Q.sigma, t);
    ecg = ecg + gaussian(R.amp, bc + R.delay, R.sigma, t);
    ecg = ecg + gaussian(S.amp, bc + S.delay, S.sigma, t);
    ecg = ecg + gaussian(T.amp, bc + T.delay, T.sigma, t);
end

% --- 6. Apply Noise (AWGN) ---
noise_level = max(0, min(100, noise_level)); % clamp
if noise_level > 0
    rng(0); % seed for reproducibility (remove for random behavior)
    ecg = ecg + (noise_level/100) * std(ecg(:)) * randn(size(ecg));
end

% --- 7. Plotting for Verification ---
figure('Name','Synthetic ECG (generate_ecg_v1)','NumberTitle','off');
plot(t, ecg, 'k', 'LineWidth', 1.0);
xlabel('Time (s)');
ylabel('Amplitude (mV)');
title(sprintf('Synthetic Clean ECG — Fs=%d Hz, HR=%d bpm, Duration=%.1f s', Fs, HR, duration));
xlim([0 duration]);
grid on;
