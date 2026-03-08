import os
import pandas as pd
import numpy as np
from scipy.signal import firwin, filtfilt, find_peaks, lfilter
# import torch


# def bandpass_filter(data, cutoff, fs, numtaps):
#     nyq = 0.5 * fs
#     low = cutoff[0] / nyq
#     high = cutoff[1] / nyq
#     taps = firwin(numtaps, [low, high], pass_zero='bandpass')
#     y = filtfilt(taps, 1, data)  # 零相位滤波
#     return y
def bandpass_filter(data, cutoff, fs, numtaps):
    nyq = 0.5 * fs
    low = cutoff[0] / nyq
    high = cutoff[1] / nyq
    taps = firwin(numtaps, [low, high], pass_zero='bandpass')

    # 打印FIR滤波器的参数（系数）
    print("FIR滤波器的系数（taps）:")
    print(np.floor(taps * (2**9)))

    # # 使用FIR滤波器进行滤波
    # filtered_data = lfilter(taps, 1, data)
    # print("data", data)
    # print("filtered_data", filtered_data)
    # # 去掉最前面的延时，并在后面补零
    # delay = (numtaps - 1) // 2
    # filtered_data = np.concatenate((filtered_data[delay:], np.zeros(delay)))

    # 使用显式for循环实现FIR滤波器
    filtered_data = np.zeros(len(data))
    # print("data", data)
    # data = np.flip(data)
    # 在数据后面补numtaps - 1个零
    data = np.pad(data, (0, 21), 'constant')
    print("data", data)
    print("data[1]", data[1])
    for n in range(len(filtered_data)):
        print("n", n)
        filtered_data[n] = 0  # 初始化累加和
        for k in range(numtaps):
            if(n + 19 - k > 0):
                # print("data[n + k]", data[n + k])
                # print("taps[k]", taps[k])
                filtered_data[n] += data[n + 19 - k] * np.floor(taps[k] * (2**9))
            else:
                break
        filtered_data[n] = filtered_data[n]
    #  // 2**9
    print("filtered_data", filtered_data)
    return filtered_data


def process_files(data, coordinates, cutoff, fs, numtaps):
    total_a = 0
    total_b = 0
    total_c = 0
    total = 0

    a_test = False
    b_test = False
    c_test = False
    last_judge = False

    # 应用带通滤波器
    filtered_data = bandpass_filter(data, cutoff, fs, numtaps)

    # 找到 filtered_data 中的峰值点
    locs, _ = find_peaks(filtered_data)

    # 检查 coordinates 的第一个值，距离1.5秒最近
    valid_locs = locs[(locs >= 12) & (locs <= 32)]
    if valid_locs.size > 0:
        idx = np.argmin(np.abs(valid_locs / fs * 1000 - 1.5))
        a_closest_loc = valid_locs[idx]
        a_test = True

    # 检查 coordinates 的第二个值，距离3.5秒最近
    valid_locs = locs[(locs >= 39) & (locs <= 71)]
    if valid_locs.size > 0:
        idx = np.argmin(np.abs(valid_locs / fs * 1000 - 3.5))
        b_closest_loc = valid_locs[idx]
        b_test = True

    # 检查 coordinates 的第三个值，距离5.5秒最近
    valid_locs = locs[(locs >= 75) & (locs <= 97)]
    if valid_locs.size > 0:
        idx = np.argmin(np.abs(valid_locs / fs * 1000 - 5.5))
        c_closest_loc = valid_locs[idx]
        c_test = True

    if c_test and b_test and a_test:
        if (abs(c_closest_loc - b_closest_loc) <= 2.2 * 15.625 and abs(
                b_closest_loc - a_closest_loc) <= 2.2 * 15.625 and
                abs(c_closest_loc - b_closest_loc) >= 1.8 * 15.625 and abs(
                    b_closest_loc - a_closest_loc) >= 1.8 * 15.625):
            last_judge = True
            total += 1

    # if last_judge:
    #     if len(coordinates) > 0 and 12 <= coordinates[0] <= 32:
    #         if abs(a_closest_loc - coordinates[0]) <= 3:
    #             total_a += 1
    #     if len(coordinates) >= 2 and 39 <= coordinates[1] <= 71:
    #         if abs(b_closest_loc - coordinates[1]) <= 3:
    #             total_b += 1
    #     if len(coordinates) >= 3 and 75 <= coordinates[2] <= 97:
    #         if abs(c_closest_loc - coordinates[2]) <= 3:
    #             total_c += 1
    if last_judge:
        if len(coordinates) > 0:
            if abs(a_closest_loc - coordinates[0]) <= 3:
                total_a += 1
        if len(coordinates) >= 2:
            if abs(b_closest_loc - coordinates[1]) <= 3:
                total_b += 1
        if len(coordinates) >= 3:
            if abs(c_closest_loc - coordinates[2]) <= 3:
                total_c += 1
    # 计算准确率
    accuracy_a = total_a / total if total > 0 else 0
    accuracy_b = total_b / total if total > 0 else 0
    accuracy_c = total_c / total if total > 0 else 0
    return total, accuracy_a, accuracy_b, accuracy_c


def main(input_folder, coordinates_folder, cutoff, fs, numtaps):
    files = [f for f in os.listdir(input_folder) if f.endswith('.csv')]
    total_a = 0
    total_b = 0
    total_c = 0
    total_count = 0

    for filename in files:
        file_path = os.path.join(input_folder, filename)
        coordinates_file_path = os.path.join(coordinates_folder, filename)

        # 读取数据文件中的第二列
        data = pd.read_csv(file_path, header=None).iloc[:, 1].values
        data = np.floor(data * (2 ** 15 - 1))
        # data = np.floor(data * (2 ** 15 - 1)) / (2 ** 15 - 1)
        # 读取对应的坐标文件
        if os.path.exists(coordinates_file_path):
            coordinates = pd.read_csv(coordinates_file_path, header=None).values.flatten()
        else:
            coordinates = []

        total, accuracy_a, accuracy_b, accuracy_c = process_files(data, coordinates, cutoff, fs, numtaps)

        total_a += accuracy_a * total
        total_b += accuracy_b * total
        total_c += accuracy_c * total
        total_count += total

    # 计算总准确率
    overall_accuracy_a = total_a / total_count if total_count > 0 else 0
    overall_accuracy_b = total_b / total_count if total_count > 0 else 0
    overall_accuracy_c = total_c / total_count if total_count > 0 else 0

    print(f'Total files processed: {total_count}')
    print(f'Overall Accuracy A: {overall_accuracy_a * 100:.2f}%')
    print(f'Overall Accuracy B: {overall_accuracy_b * 100:.2f}%')
    print(f'Overall Accuracy C: {overall_accuracy_c * 100:.2f}%')


if __name__ == "__main__":
    input_folder = 'D:\\learn\\filter\\ABR\\abr\\python\\newtrain'
    coordinates_folder = 'D:\\learn\\filter\\ABR\\abr\\python\\motify2motify'
    cutoff = [100, 3000.0]  # 带通滤波器的截止频率
    fs = 15625.0  # 采样频率
    numtaps = 40  # 滤波器阶数

    main(input_folder, coordinates_folder, cutoff, fs, numtaps)
