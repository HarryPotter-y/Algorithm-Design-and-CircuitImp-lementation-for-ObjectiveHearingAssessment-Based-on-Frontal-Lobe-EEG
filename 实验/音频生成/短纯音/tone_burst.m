% close all;
% clear;
% clc;
% %% 
% % 设置参数
% bps = 16; 
% frequency = 500; % 正弦波频率为500Hz
% sampling_rate = 96000; % 采样率为44000Hz
% duration = 0.006; % 信号持续时间为1秒
% duration_click = 3;
% fs = 40;% 给声音速率
% free_time = 1/fs - duration;
% chirpRepeat = 1500*12;
% filename = '250hz_tone_burst_click.wav';
% 
% % 生成时间向量
% t = 0:1/sampling_rate:duration-1/sampling_rate;
% t_click = 0:1/sampling_rate:duration_click-1/sampling_rate;
% % 生成500Hz正弦波
% sinewave = sin(2*pi*frequency*t);
% 
% % 添加Blackman窗口
% blackman_window = blackman(length(sinewave));
% sinewave_windowed = sinewave .* blackman_window';
% 
% zeropadding = zeros(1, round(free_time * sampling_rate)); % 作为chirp间隔数据使用
% y = [sinewave_windowed, zeropadding];
% y_1 = repmat(y, 1, 4);
% t_1 = 0:1/sampling_rate:length(y_1)-1/sampling_rate;
% 
% plot(t_1, y_1);
% title('40Hz AERP刺激声');
% y = repmat(y, 1, chirpRepeat); 
% 
% 
% % 绘制波形
% subplot(2,1,1);
% plot(t, sinewave);
% title('原始正弦波');
% 
% subplot(2,1,2);
% plot(t, sinewave_windowed);
% title('添加Blackman窗口后的波形');
% 
% figure()
% plot(y);
% title('整个刺激声');
% % %% 前面加click
% % click = (square(2*pi*fs*t_click,0.1)+1)/2;    % 生成第一个声音片段，注意需要用db2mag()函数把dB转换成magnitude。
% % y = [click, y];
% % figure(2)
% % plot((0:length(y)-1)/sampling_rate, y);
% % 播放音频
% % sound(sinewave_windowed, sampling_rate);
% audiowrite(filename,y,sampling_rate,'BitsPerSample',bps);  % 存储.wav音频文件，文件名在参数定义里设置
% AudioInfo = audioinfo(filename);                 % 这里不用加分号，可以顺便在命令窗口看看写入文件的打印信息


close all;
clear;
clc;

%% 参数设置
frequency = 500;       % 正弦波频率(Hz)
sampling_rate = 96000; % 采样率(Hz)
duration = 0.006;      % 单段有效信号持续时间(s)
fs = 40;               % 刺激速率(Hz)
total_duration = 600;  % 总时长600秒=10分钟

%% 信号生成
% 计算单个周期参数
free_time = 1/fs - duration; % 间隔时间
samples_per_cycle = round(sampling_rate*(duration + free_time));

% 生成单个周期的加窗正弦波
t = 0:1/sampling_rate:duration-1/sampling_rate;
sinewave = sin(2*pi*frequency*t);
blackman_window = blackman(length(sinewave))';
sinewave_windowed = sinewave .* blackman_window;

% 计算需要重复的次数
total_cycles = round(total_duration * fs);
zeropadding = zeros(1, round(free_time * sampling_rate));
single_cycle = [sinewave_windowed, zeropadding];

% 生成完整信号（优化内存管理）
y = repmat(single_cycle, 1, total_cycles);

%% 音频文件保存
filename = '500hz_10min_tone_burst.wav';
audiowrite(filename, y, sampling_rate, 'BitsPerSample', 24); % 24位高精度保存

%% 信号验证（绘制前5秒）
t_plot = (0:5*sampling_rate-1)/sampling_rate;
figure('Position', [100, 100, 900, 500]);
plot(t_plot*1000, y(1:5*sampling_rate), 'b', 'LineWidth', 1);
xlabel('时间 (ms)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('幅值', 'FontSize', 12, 'FontWeight', 'bold');
title('500Hz刺激声(前5秒)', 'FontSize', 14, 'FontWeight', 'bold');
grid on;
xlim([0 5000]); % 显示5秒
ylim([-1.1 1.1]);

% 标注单个burst区域
for i = 0:4
    rectangle('Position', [i*(duration+free_time)*1000, -1, duration*1000, 2],...
              'EdgeColor', [1 0.5 0], 'LineWidth', 1, 'LineStyle', '--');
end
legend('音频信号', '有效刺激区间', 'Location', 'northeast');

fprintf('已生成10分钟刺激声，保存为: %s\n', filename);
fprintf('文件信息: %.1fHz正弦波, %.1fms持续时间, %.1fms间隔\n',...
        frequency, duration*1000, free_time*1000);