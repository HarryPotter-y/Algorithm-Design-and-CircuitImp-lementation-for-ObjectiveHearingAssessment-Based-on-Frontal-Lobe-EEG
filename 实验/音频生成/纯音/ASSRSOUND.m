close all;
clear;
clc;
%% 
% 设置参数
bps = 16; 
FM_rate = 1;                            %调频百分之二十
DurationTime = 360;

carrier_frequency_500 = 500 * FM_rate; % 载波频率为500Hz
modulation_frequency_75 = 75; % 调制信号频率为75Hz

carrier_frequency_1000 = 1000 * FM_rate; % 载波频率为1000Hz
modulation_frequency_80 = 80; % 调制信号频率为100Hz

carrier_frequency_2000 = 2000 * FM_rate; % 载波频率为1000Hz
modulation_frequency_85 = 85; % 调制信号频率为100Hz

carrier_frequency_4000 = 4000 * FM_rate; % 载波频率为1000Hz
modulation_frequency_90 = 90; % 调制信号频率为100Hz

carrier_frequency_2000 = 6000 * FM_rate; % 载波频率为1000Hz
modulation_frequency_40 = 40; % 调制信号频率为100Hz
% time = 9*60;%20秒
modulation_index = 1; % 调制深度为100%，即1
sampling_rate = 96000;
filename = 'ASSR-R-6000-40.wav';
%% 
% 生成时间向量
t = 0:1/sampling_rate:DurationTime - 1/sampling_rate; % 采样率为10000Hz，持续时间为1秒
%% 
% 生成未调制的载波信号
unmodulated_carrier_500 = sin(2 * pi * carrier_frequency_2000 * t);

% 生成调制信号
modulation_signal_75 = modulation_index * sin(2 * pi * modulation_frequency_40 * t);

% 进行幅度调制
modulated_signal_1 = (1 + modulation_signal_75) .* unmodulated_carrier_500 / 2;
%% 

% 生成未调制的载波信号
unmodulated_carrier_1000 = sin(2*pi*carrier_frequency_1000*t);

% 生成调制信号
modulation_signal_80 = modulation_index * sin(2*pi*modulation_frequency_80*t);

% 进行幅度调制
modulated_signal_2 = (1 + modulation_signal_80) .* unmodulated_carrier_1000 / 2;
%% 
% 生成未调制的载波信号
unmodulated_carrier_2000 = sin(2*pi*carrier_frequency_2000*t);

% 生成调制信号
modulation_signal_85 = modulation_index * sin(2*pi*modulation_frequency_85*t);

% 进行幅度调制
modulated_signal_3 = (1 + modulation_signal_85) .* unmodulated_carrier_2000 / 2;
%% 
% 生成未调制的载波信号
unmodulated_carrier_4000 = sin(2 * pi * carrier_frequency_4000 * t);

% 生成调制信号
modulation_signal_90 = modulation_index * sin(2 * pi * modulation_frequency_90 * t);

% 进行幅度调制
modulated_signal_4 = (1 + modulation_signal_90) .* unmodulated_carrier_4000 / 2;
%% 
modulated_signal = modulated_signal_1;
% modulated_signal = (modulated_signal_4 + modulated_signal_4 + modulated_signal_4 + modulated_signal_4)/4;
% modulated_signal = repmat(modulated_signal, 1, time); 
% 绘制波形
% subplot(3,1,1);
% plot(t, unmodulated_carrier);
% title('未调制的载波信号');
% 
% subplot(3,1,2);
% plot(t, modulation_signal);
% title('调制信号');

% subplot(3,1,3);
figure(1);hold on;
plot(modulated_signal);
title('经过幅度调制后的信号');


% 计算频谱
nfft = length(t); % FFT点数
f = (-sampling_rate/2:sampling_rate/nfft:sampling_rate/2-sampling_rate/nfft); % 频率轴

% 计算调制后信号的FFT
modulated_signal_fft = fftshift(fft(modulated_signal, nfft));

% 绘制频谱图
figure(2);hold on;
plot(f, abs(modulated_signal_fft));
title('调制后波形的频谱图');
xlabel('频率 (Hz)');
ylabel('幅度');

% 显示频谱图的x轴范围
xlim([-6000 6000]);

% 显示网格线
grid on;
% 播放音频
% sound(modulated_signal, 10000);
audiowrite(filename,modulated_signal,sampling_rate,'BitsPerSample',bps);  % 存储.wav音频文件，文件名在参数定义里设置
AudioInfo = audioinfo(filename);                 % 这里不用加分号，可以顺便在命令窗口看看写入文件的打印信息
