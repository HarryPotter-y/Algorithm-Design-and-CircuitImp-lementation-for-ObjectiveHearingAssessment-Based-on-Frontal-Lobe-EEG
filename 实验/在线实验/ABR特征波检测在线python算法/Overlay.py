import time
import datetime
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler
import pandas as pd
import numpy as np
from scipy.signal import find_peaks
import scipy.signal as signal
import pygame
import matplotlib.pyplot as plt
from scipy.signal import tf2zpk
from scipy import signal
from matplotlib.widgets import Button, TextBox  # 导入 Button 和 TextBox

fs = 15625

plt.ion()
# 创建一个图形窗口
# fig, ax = plt.subplots()
fig, ax = plt.subplots(figsize=(12, 6))  # Larger figure size
plt.subplots_adjust(bottom=0.2)  # 调整底部边距，为按钮留出空间
# 定义需要绘制阴影的区域
shadow_regions = [(0.8, 2), (2.8, 4), (4.9, 6.2)]

# 在每个区域内绘制阴影
for start, end in shadow_regions:
    plt.axvspan(start, end, ymin=0, ymax=0.9, color='gray', alpha=0.3)  # 限制 y 轴范围

# 单段数据叠加
def overlay(peaks, data):
    empty_array = np.zeros(round(fs * 0.009))  # 创建一个全零数组
    # print("len(empty_array)", len(empty_array))
    for peak in peaks:
        if ((peak + round(fs * 0.009)) <= (len(data) - 1)):
            # if all((  x < 550) for x in data[peak:peak + round(fs * 0.008)]):
            empty_array = empty_array + data[peak:peak + round(fs * 0.009)]
    empty_array = empty_array/len(peaks)
    print("len(peaks)", len(peaks))
    return empty_array, len(peaks)


# 动态调整纵轴范围
def adjust_y_axis(ax, data):
    # 取中间 80% 的数据
    mid_start = int(len(data) * 0.1)
    mid_end = int(len(data) * 0.9)
    mid_data = data[mid_start:mid_end]

    # 计算中间部分的最小值和最大值
    y_min = np.min(mid_data)
    y_max = np.max(mid_data)

    # 设置纵轴范围
    ax.set_ylim(y_min - 0.1 * (y_max - y_min), y_max + 0.1 * (y_max - y_min))


# # 定义按钮点击事件
# def save_data_and_plot(event):
#     # 保存图像
#     fig.savefig('plot.png')
#     print("图像已保存为 plot.png")
#
#     # 保存数据
#     np.savetxt('data.txt', np.column_stack((t, buffer1_brain_overlay)), header='Time\tAmplitude', delimiter='\t')
#     print("数据已保存为 data.txt")
import os
import numpy as np

def save_data_and_plot(event):
    # 确保至少有128个点，不足则补零
    min_length = 128
    data = np.asarray(buffer1_brain_overlay[:min_length])  # 只取前128个点

    if len(data) < min_length:
        data = np.pad(data, (0, min_length - len(data)), 'constant', constant_values=0)

    # 计算中间0.1-0.8范围的实际边界
    mid_start = int(len(data) * 0.1)
    mid_end = int(len(data) * 0.8)
    mid_data = data[mid_start:mid_end]

    mid_min = np.min(mid_data)
    mid_max = np.max(mid_data)

    # 关键修正：使用np.clip正确限幅
    processed_data = np.clip(data, mid_min, mid_max)

    # 生成唯一文件名函数
    def get_unique_filename(base_name, extension):
        counter = 1
        while True:
            if not os.path.exists(f"{base_name}{extension}"):
                return f"{base_name}{extension}"
            new_name = f"{base_name}_{counter}{extension}"
            if not os.path.exists(new_name):
                return new_name
            counter += 1

    # 获取唯一的图像和数据文件名
    img_filename = get_unique_filename("plot", ".png")
    data_filename = get_unique_filename("data", ".txt")

    # 保存
    fig.savefig(img_filename)
    np.savetxt(data_filename, processed_data, fmt='%.6f', delimiter='\n')
    print(f"图像已保存为 {img_filename}")
    print(f"数据已保存为 {data_filename}（限幅范围：[{mid_min:.3f}, {mid_max:.3f}]）")


# 5 点移动平均滤波
def moving_average_5(data):
    window_size = 7
    weights = np.ones(window_size) / window_size
    return signal.convolve(data, weights, mode='same')


# 定义一个事件处理类，用于处理文件夹变化事件
class FolderHandler(FileSystemEventHandler):
    def __init__(self):
        super().__init__()
        self.stop_observing = False

    def on_created(self, event):
        if event.is_directory:
            print(f"发现新文件夹: {event.src_path}")
            current_time = datetime.datetime.now()
            formatted_time = current_time.strftime("%Y-%m-%d %H:%M:%S.%f")
            print("当前时间（精确到毫秒）：", formatted_time)
            global newfilepath_1, newfilepath_2
            newfilepath_1 = event.src_path + "/EP/CD_FB_FC_74_58_C9-2-2.csv"  # 脑电数据
            newfilepath_2 = event.src_path + "/EP/CD_FB_FC_74_58_C9-3-3.csv"  # 音频数据
            self.stop_observing = True


# 滤波找峰值，平均叠加
def overlay_whole(buffer1_brain, buffer1_wav):
    # 对音频数据进行简单处理
    avg_wave1 = 0.6 * (max(buffer1_wav) - min(buffer1_wav)) + min(buffer1_wav)

    # 对脑电数据滤波
    # 设计滤波器
    # 设计 FIR 带通滤波器
    numtaps = 40  # 滤波器长度（阶数）
    cutoff = [100, 2000]  # 截止频率（带通范围）
    b = signal.firwin(numtaps, cutoff, pass_zero=False, fs=fs)  # FIR 滤波器系数

    # 2. 添加50Hz陷波器
    notch_freq = 50.0  # 要滤除的频率 (Hz)
    quality_factor = 5.0  # 品质因数，控制带宽

    # 设计IIR陷波滤波器
    b_notch, a_notch = signal.iirnotch(notch_freq, quality_factor, fs)
    # order = 4
    # low = 100
    # high = 2000
    # b, a = signal.butter(order, [low, high], btype='band', fs=fs)
    # # 检查滤波器稳定性
    # z, p, k = tf2zpk(b, a)
    # if np.any(np.abs(p) >= 1):
    #     print("滤波器不稳定")
    # else:
    #     print("滤波器稳定")
    # 应用零相移滤波
    if np.isnan(buffer1_brain).any():
        print("滤波前buffer1_brain 包含无效数据")
    else:
        print("滤波前buffer1_brain 数据正确")
    # buffer1_brain_overlay = signal.filtfilt(b, a, buffer1_brain)
    buffer1_brain_overlay = signal.filtfilt(b, 1, buffer1_brain)  # FIR零相滤波
    buffer1_brain_overlay = signal.filtfilt(b_notch, a_notch, buffer1_brain_overlay) # 陷波器
    # print("buffer1_brain_overlay", buffer1_brain_overlay)
    # 寻找峰值
    peaks_wav1, _ = find_peaks(buffer1_wav, height=avg_wave1, distance=fs / (clink_fs + 1))
    if np.isnan(peaks_wav1).any():
        print("peaks_wav1 包含无效数据")
    else:
        print("peaks_wav1 数据正确")
    buffer1_brain_overlay, len_peaks = overlay(peaks_wav1, buffer1_brain_overlay)

    # buffer1_brain_overlay = signal.filtfilt(b, a, buffer1_brain_overlay)

    if np.isnan(buffer1_brain_overlay).any():
        print("滤波后buffer1_brain 包含无效数据")
    else:
        print("滤波后buffer1_brain 数据正确")
    if np.isnan(buffer1_brain_overlay).any():
        print("叠加平均后的buffer1_brain_overlay 包含无效数据")
    else:
        print("叠加平均后的buffer1_brain_overlay 数据正确")
    return buffer1_brain_overlay, len_peaks


# 创建保存按钮（增大字体）
ax_button = plt.axes([0.2, 0.05, 0.25, 0.075])
btn = Button(ax_button, 'Save Imag and Data')
btn.label.set_fontsize(18)  # 按钮文字大小

# 创建叠加次数文本框（增大字体）
ax_text_box = plt.axes([0.65, 0.05, 0.3, 0.075])
text_box = TextBox(ax_text_box, 'Average Time: ', initial='0')
text_box.label.set_fontsize(18)  # 标签文字大小
text_box.text_disp.set_fontsize(18)  # 显示文字大小

if __name__ == "__main__":
    global t, buffer1_brain_overlay  # 声明为全局变量
    fs = 15625
    clink_fs = 11.1
    t = np.linspace(0, fs * 0.009 - 1, int(fs * 0.009)) / fs * 1000
    # print("len(t)", len(t))
    # 加载音频文件
    pygame.mixer.init()  # 初始化音频模块
    sound = pygame.mixer.Sound("/home/nexdev/Desktop/YF/pythonproject/pythonproject/11.1HZ_square_100db1h.wav")  # 替换为你的音频文件路径
    # sound = pygame.mixer.Sound("/home/nexdev/桌面/yf/pythonproject/22.2hz.wav")  # 替换为你的音频文件路径

    # 创建音频播放器
    channel = pygame.mixer.Channel(0)

    # 设置音乐的音量
    volume = 1
    channel.set_volume(volume)

    # 监视的文件夹路径
    folder_to_watch = "/home/nexdev/EPStudio_BLEHUB0.2/Data/"

    # 创建一个观察者对象
    observer = Observer()

    # 将事件处理类绑定到观察者，并指定要监视的文件夹
    event_handler = FolderHandler()
    observer.schedule(event_handler, path=folder_to_watch, recursive=False)

    # 启动观察者
    observer.start()

    while not event_handler.stop_observing:
        time.sleep(1)

    # 等待观察者线程结束
    observer.stop()
    observer.join()

    print("have find the new folder")
    # 开始播放音乐
    channel.play(sound)
    print("start to sound")

    # 90秒以后读取最初的文件
    startclicknum = 10
    time.sleep(startclicknum)
    # numtocount = 90 * fs

    a = "/home/nexdev/EPStudio_BLEHUB0.2/Data/2025-03-07_023030/EP/CD_FB_FC_74_58_C9-2-2.csv"
    b = "/home/nexdev/EPStudio_BLEHUB0.2/Data/2025-03-07_023030/EP/CD_FB_FC_74_58_C9-3-3.csv"
    # 从 Excel 文件导入脑电数据
    data_1 = pd.read_csv(newfilepath_1)
    data_2 = pd.read_csv(newfilepath_2)
    data_1 = np.array(data_1)
    data_1 = data_1[:int(5 * fs), 2]
    data_2 = np.array(data_2)
    data_2 = data_2[:int(5 * fs), 2]

    if np.isnan(data_1).any():
        print("data_1 包含无效数据")
    else:
        print("data_1 数据正确")

    if np.isnan(data_2).any():
        print("data_2 包含无效数据")
    else:
        print("data_2 数据正确")
    len_last = int(9 * fs)
    buffer1_brain_overlay, last_len_peaks = overlay_whole(data_1, data_2)
    # buffer1_brain_overlay = moving_average_5(buffer1_brain_overlay)
    # 初始绘图
    print("t", len(t))
    print("moving_average_5(buffer1_brain_overlay)", len(moving_average_5(buffer1_brain_overlay)))
    buffer1_brain_overlay = buffer1_brain_overlay[:len(t)]
    # line, = ax.plot(t, moving_average_5(buffer1_brain_overlay))
    # adjust_y_axis(ax, moving_average_5(buffer1_brain_overlay))  # 动态调整纵轴范围
    # # 定义需要绘制阴影的区域
    # shadow_regions = [(0.8, 2), (2.8, 4), (4.9, 6.2)]
    # # 更新文本框内容
    # text_box.set_val(str(last_len_peaks))
    # # 在每个区域内绘制阴影
    # for start, end in shadow_regions:
    #     plt.axvspan(start, end, color='gray', alpha=0.3)  # 设置阴影颜色和透明度
    # plt.draw()
    # plt.pause(2)  # 短暂暂停以显示更新
    # 初始绘图设置
    line, = ax.plot(t, moving_average_5(buffer1_brain_overlay),
                    color='black',  # 黑色线条
                    linewidth=4,  # 线宽4磅
                    label='ABR')  # 添加图例标签

    # 设置坐标轴标签和标题（增大字体）
    ax.set_xlabel('TIME (ms)', fontsize=14)
    ax.set_ylabel('AM (µV)', fontsize=14)
    ax.set_title('ABR TEST', fontsize=16)

    # 获取当前x轴范围
    x_min, x_max = ax.get_xlim()
    # 设置主要刻度为1-8
    ax.set_xticks(np.arange(1, 9))

    # 添加网格线
    ax.grid(True, linestyle='--', alpha=0.6)

    # 添加图例（增大字体）
    ax.legend(fontsize=12)

    # 设置坐标轴刻度标签大小
    ax.tick_params(axis='both', which='major', labelsize=12)

    # 绘制阴影区域（降低透明度）
    for start, end in shadow_regions:
        ax.axvspan(start, end, color='gray', alpha=0.2, ymin=0, ymax=0.9)

    # 创建保存按钮（增大字体）
    ax_button = plt.axes([0.2, 0.05, 0.25, 0.075])
    btn = Button(ax_button, 'Save Imag and Data')
    btn.label.set_fontsize(18)  # 按钮文字大小
    # 绑定回调函数
    btn.on_clicked(save_data_and_plot)  # 关键添加
    # 创建叠加次数文本框（增大字体）
    ax_text_box = plt.axes([0.65, 0.05, 0.3, 0.075])
    text_box = TextBox(ax_text_box, 'Average Time: ', initial='0')
    text_box.label.set_fontsize(18)  # 标签文字大小
    text_box.text_disp.set_fontsize(18)  # 显示文字大小
    # ========================================

    adjust_y_axis(ax, moving_average_5(buffer1_brain_overlay))
    plt.draw()
    plt.pause(2)

    for i in range(0, 10000):
        newtime = 2
        time.sleep(newtime)
        while True:
            # 从 Excel 文件导入脑电数据
            data_1 = pd.read_csv(newfilepath_1)
            data_1 = np.array(data_1)
            data_1 = data_1[len_last + int(i * fs):len_last + int((i + newtime) * fs), 2]
            # 从 Excel 文件导入音频数据
            data_2 = pd.read_csv(newfilepath_2)
            data_2 = np.array(data_2)
            data_2 = data_2[len_last + int(i * fs):len_last + int((i + newtime) * fs), 2]
            # print("===== data_1 数据类型 =====")
            # for idx, value in enumerate(data_1):
            #     print(f"第 {idx} 个元素: 值 = {value}, 类型 = {type(value)}")
            if all(isinstance(x, np.float64) for x in data_1) and all(isinstance(x, np.float64) for x in data_2):
                print("data_1 data_2数据都是数字，继续处理")
                break
            else:
                print("data_1 data_2数据包含非数字，等待 1 秒后重试")
                time.sleep(1)

        if np.isnan(data_1).any():
            print("data_1 包含无效数据")
        else:
            print("data_1 数据正确")

        if np.isnan(data_2).any():
            print("data_2 包含无效数据")
        else:
            print("data_2 数据正确")
        new_overlay, len_peaks = overlay_whole(data_1, data_2)
        new_overlay = new_overlay[:len(t)]
        # plt.ion
        # 初始绘图
        buffer1_brain_overlay = (buffer1_brain_overlay * last_len_peaks + new_overlay * len_peaks) / (
                    last_len_peaks + len_peaks)
        last_len_peaks = last_len_peaks + len_peaks
        # buffer1_brain_overlay = moving_average_5(buffer1_brain_overlay)
        line.set_ydata(moving_average_5(buffer1_brain_overlay))  # 更新数据
        adjust_y_axis(ax, moving_average_5(buffer1_brain_overlay))  # 动态调整纵轴范围
        # 定义需要绘制阴影的区域
        shadow_regions = [(0.8, 2), (2.8, 4), (4.9, 6.2)]
        # 更新文本框内容
        text_box.set_val(str(last_len_peaks))
        # 在每个区域内绘制阴影
        for start, end in shadow_regions:
            plt.axvspan(start, end, color='gray', alpha=0.3)  # 设置阴影颜色和透明度
        plt.draw()  # 重新绘制图形
        plt.pause(1)  # 短暂暂停以显示更新
