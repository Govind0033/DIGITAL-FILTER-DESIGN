% MATLAB script: FIR filter design & simulation comparison
% Simple 4-tap averaging FIR filter and test signals

% Coefficients (simple average low-pass)
h = [0.25 0.25 0.25 0.25];

% Test signals
impulse = [1 zeros(1,15)];
step = ones(1,16);
n = 0:15;
sinusoid = round(3000*sin(2*pi*2*n/16)); % small integer samples

% Filter with MATLAB's filter
y_imp = filter(h,1,impulse);
y_step = filter(h,1,step);
y_sin = filter(h,1,sinusoid);

% Plot
figure;
subplot(3,1,1); stem(y_imp); title('Impulse response'); xlabel('n'); ylabel('y[n]');
subplot(3,1,2); stem(y_step); title('Step response'); xlabel('n'); ylabel('y[n]');
subplot(3,1,3); stem(y_sin); title('Sinusoid response'); xlabel('n'); ylabel('y[n]');

% Print numerical outputs to console
disp('Impulse response (MATLAB):'); disp(y_imp');
disp('Step response (MATLAB):'); disp(y_step');
disp('Sinusoid response (MATLAB):'); disp(y_sin');
