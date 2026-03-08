clear; close all; clc;

%% 参数设置
fs = 96000;                 % 采样率 (Hz)
pulse_duration = 100e-6;    % 单脉冲宽度 (100 μs)
stim_freq = 11.1;           % 刺激频率 (Hz)
total_duration = 10 * 60;   % 总时长 10分钟 -> 600秒
vol = 0;                    % 音量 (dBFS)
filename = '11.1_10min.wav'; % 输出文件名

%% 生成时间轴
t = 0:1/fs:total_duration;
num_samples = length(t);
y_left = zeros(1, num_samples);  % 左声道
y_right = zeros(1, num_samples); % 右声道

%% 生成脉冲序列（优化计算速度）
pulse_width = round(pulse_duration * fs);
period = round(fs / stim_freq);

% 预计算脉冲位置
pulse_starts = 1:period:num_samples-pulse_width;
pulse_ends = pulse_starts + pulse_width - 1;

% 生成正负交替脉冲
for i = 1:length(pulse_starts)
    if mod(i, 2) == 1
        % 正脉冲
        y_left(pulse_starts(i):pulse_ends(i)) = db2mag(vol);
        y_right(pulse_starts(i):pulse_ends(i)) = db2mag(vol);
    else
        % 负脉冲
        y_left(pulse_starts(i):pulse_ends(i)) = -db2mag(vol);
        y_right(pulse_starts(i):pulse_ends(i)) = -db2mag(vol);
    end
end

%% 合成立体声信号
y_stereo = [y_left; y_right]';

%% 可视化前0.5秒
figure('Position', [100 100 800 600]);
plot_samples = round(0.5 * fs);
plot_t = (0:plot_samples-1)/fs*1000; % 毫秒

subplot(2,1,1);
stem(plot_t, y_left(1:plot_samples), 'filled', 'MarkerSize', 2, 'Color', [0 0.5 0.8]);
title('左声道 (前500ms)');
ylabel('幅值');
grid on;
xlim([0 500]);

subplot(2,1,2);
stem(plot_t, y_right(1:plot_samples), 'filled', 'MarkerSize', 2, 'Color', [0.8 0.2 0.2]);
title('右声道 (前500ms)');
xlabel('时间 (ms)');
ylabel('幅值');
grid on;
xlim([0 500]);

sgtitle(sprintf('正负交替脉冲刺激 (%.1fHz, %dμs脉冲)', stim_freq, pulse_duration*1e6));

%% 保存为16-bit WAV文件（约220MB）
audiowrite(filename, y_stereo, fs, 'BitsPerSample', 16);
disp(['文件已保存: ' filename]);
disp(['文件大小: ' num2str(600*fs*2*2/1024/1024, '%.1f') ' MB']); % 16-bit=2bytes

%% 验证文件
info = audioinfo(filename);
disp(['实际时长: ' num2str(info.Duration/60, '%.1f') ' 分钟']);