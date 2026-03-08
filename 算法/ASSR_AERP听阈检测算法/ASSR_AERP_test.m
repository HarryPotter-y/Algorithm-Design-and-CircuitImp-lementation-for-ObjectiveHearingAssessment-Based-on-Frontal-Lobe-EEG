% 清除工作区变量并关闭所有图形窗口
close all;
clear;
clc;

%% 读取CSV文件
parentFolderPath = "D:\learn\filter\ASSR\data\L";  % 替换为你的父文件夹路径
subFolders = dir(parentFolderPath);
subFolders = subFolders([subFolders.isdir]);
subFolders = subFolders(~ismember({subFolders.name}, {'.', '..'}));

% 设置图形参数
labelFontSize = 18;
titleFontSize = 24;
lineWidth = 10;
markerSize = 14;  % 缩小普通点的尺寸
highlightMarkerSize = 18;  % 关键点尺寸

for folderIndex = 1:length(subFolders)
    currentFolderName = subFolders(folderIndex).name;
    filename = fullfile(parentFolderPath, currentFolderName, 'EP', 'CD_FB_FC_74_58_C9-2-2.csv');
    
    data = readmatrix(filename);
    fs = 7812;
    OverlayTime = 30;
    sweep = 1;
    
    %% 数据处理
    firstColumn = data(:, 3);
    
    % 设计滤波器
    f0 = 40;
    f_min = 30;  % 改为30Hz下限
    f_max = 50;  % 改为50Hz上限
    
    dfilter = designfilt('bandpassfir', 'StopbandFrequency1', round(f_min / 2), ...
                         'PassbandFrequency1', f_min, 'PassbandFrequency2', f_max, ...
                         'StopbandFrequency2', round(f_max * 2), 'StopbandAttenuation1', 6, ...
                         'PassbandRipple', 1, 'StopbandAttenuation2', 6, 'SampleRate', fs);
    
    % 信号叠加平均
    t = (0 : round(fs * sweep) - 1) / fs;
    results = zeros(round(fs * sweep), 1);
    
    for i = 1 : round(fs * sweep) : OverlayTime * round(fs * sweep)
        results = results + firstColumn(i : i + round(fs * sweep) - 1, 1);
    end
    
    results = results / OverlayTime;
    results = filtfilt(dfilter, results - results(1));
    
    % 归一化
    results = (results - min(results)) / (max(results) - min(results));
    
    %% 频谱分析（离散化显示）
    N = length(results);
    frequencies = (0:N-1) * (fs / N);
    spectrum = abs(fft(results));
    
    % 只保留30-50Hz
    freqRange = (frequencies >= 30) & (frequencies <= 50);
    frequencies = frequencies(freqRange);
    spectrum = spectrum(freqRange);
    
    % 找到关键频率点
    [~, idx40] = min(abs(frequencies - 40));
    [~, idx38] = min(abs(frequencies - 38));
    [~, idx42] = min(abs(frequencies - 42));
    
    % 获取幅值
    amp40 = spectrum(idx40);
    amp38 = spectrum(idx38);
    amp42 = spectrum(idx42);
    
    %% 绘制离散频谱图
    figure('Position', [100, 100, 800, 500]);
    
    % 绘制所有频率点（蓝色小点）
    stem(frequencies, spectrum, 'b', 'LineWidth', 10, 'Marker', 'o',...
        'MarkerSize', markerSize, 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'b');
    hold on;
    
    % 高亮关键频率点（不同颜色）
    stem(frequencies(idx38), amp38, 'g', 'filled', 'LineWidth', lineWidth, 'MarkerSize', highlightMarkerSize);
    stem(frequencies(idx40), amp40, 'r', 'filled', 'LineWidth', lineWidth, 'MarkerSize', highlightMarkerSize);
    stem(frequencies(idx42), amp42, 'g', 'filled', 'LineWidth', lineWidth, 'MarkerSize', highlightMarkerSize);

    % 设置图形属性
    title(['ASSR频谱分析 (30-50Hz) - ', currentFolderName], 'FontSize', titleFontSize, 'FontWeight', 'bold');
    xlabel('频率 (Hz)', 'FontSize', labelFontSize, 'FontWeight', 'bold');
    ylabel('幅值', 'FontSize', labelFontSize, 'FontWeight', 'bold');
    xlim([35 45]);
    grid off;
    set(gca, 'FontSize', 24, 'FontWeight', 'bold');
    
    %% 绘制时域图
    figure('Position', [150, 150, 800, 500]);
    
    % 绘制时域信号
    plot(t, results, 'b', 'LineWidth', lineWidth);
    
    % 设置图形属性
    title(['ASSR时域信号 - ', currentFolderName], 'FontSize', titleFontSize, 'FontWeight', 'bold');
    xlabel('时间 (s)', 'FontSize', labelFontSize, 'FontWeight', 'bold');
    ylabel('幅值', 'FontSize', labelFontSize, 'FontWeight', 'bold');
    xlim([0 max(t)]);
    grid on;
    set(gca, 'FontSize', 24, 'FontWeight', 'bold');
    
    %% 判断条件
    if (3*amp40 / (amp38 + amp40 + amp42)) <= 1
        disp(['[注意] 40Hz响应不足: ', currentFolderName]);
    end
end