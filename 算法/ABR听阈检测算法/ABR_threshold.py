import time
import datetime
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler
import pandas as pd
import numpy as np
from scipy.signal import find_peaks
import scipy.signal as signal
from pydub import AudioSegment
import simpleaudio as sa
import time



# 脑电数据分段
def dataspilt(numtocount, data_1, data_2):
    # numtocount = 39 * 3  # 取前numtocounts的数据做最初的判断
    buffer1_brain = data_1[0:int(round(numtocount / 3) - 1)]
    buffer2_brain = data_1[int(round(numtocount / 3)):int(round(2 * numtocount / 3) - 1)]
    buffer3_brain = data_1[int(round(2 * numtocount / 3)):int(numtocount - 1)]
    # 音频数据分段
    buffer1_wav = abs(data_2[0:int(round(numtocount / 3) - 1)])
    buffer2_wav = abs(data_2[int(round(numtocount / 3)):int(round(2 * numtocount / 3) - 1)])
    buffer3_wav = abs(data_2[int(round(2 * numtocount / 3)):int(numtocount - 1)])
    return buffer1_brain, buffer2_brain, buffer3_brain, buffer1_wav, buffer2_wav, buffer3_wav


# 单段数据叠加
def overlay(peaks, data):
    empty_array = np.zeros(round(fs * 0.009))  # 创建一个全零数组
    for peak in peaks:
        if ((peak + round(fs * 0.009)) <= (len(data) - 1)):
            empty_array = empty_array + data[peak:peak + round(fs * 0.009)]
    empty_array = empty_array/len(peaks)
    return empty_array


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
            newfilepath_1 = event.src_path + "/EP/CD_FB_FC_74_58_C9-2-2.csv"
            newfilepath_2 = event.src_path + "/EP/CD_FB_FC_74_58_C9-3-3.csv"
            self.stop_observing = True


def xcorrforthreedata(buffer1_brain_overlay, buffer2_brain_overlay, buffer3_brain_overlay):
    # 做互相关
    xcorr1 = np.correlate(buffer1_brain_overlay, buffer2_brain_overlay, "full")
    xcorr2 = np.correlate(buffer2_brain_overlay, buffer3_brain_overlay, "full")
    xcorr3 = np.correlate(buffer1_brain_overlay, buffer3_brain_overlay, "full")
    maxpoint_1 = np.argmax(abs(xcorr1)) + 1 - len(buffer1_brain_overlay)
    maxpoint_2 = np.argmax(abs(xcorr2)) + 1 - len(buffer2_brain_overlay)
    maxpoint_3 = np.argmax(abs(xcorr3)) + 1 - len(buffer3_brain_overlay)
    print(abs(maxpoint_1), abs(maxpoint_2), abs(maxpoint_3))
    clicktonextlevel = False
    L = 2  # 最大延迟的点数
    if (abs(maxpoint_1) <= L and abs(maxpoint_2) <= L and abs(maxpoint_3) <= L):
        # print(abs(maxpoint_1), abs(maxpoint_2), abs(maxpoint_3))
        clicktonextlevel = True
    return clicktonextlevel

# 滤波找峰值，平均叠加
def overlay_whole(buffer1_brain, buffer2_brain, buffer3_brain, buffer1_wav, buffer2_wav, buffer3_wav):
    # 对音频数据进行简单处理
    avg_wave1 = 0.6 * (max(buffer1_wav) - min(buffer1_wav)) + min(buffer1_wav)
    avg_wave2 = 0.6 * (max(buffer2_wav) - min(buffer2_wav)) + min(buffer2_wav)
    avg_wave3 = 0.6 * (max(buffer3_wav) - min(buffer3_wav)) + min(buffer3_wav)

    # 对脑电数据滤波
    # 设计滤波器
    order = 4
    low = 100
    high = 2000
    b, a = signal.butter(order, [low, high], btype='band', fs=fs)
    # 应用零相移滤波
    buffer1_brain = signal.filtfilt(b, a, buffer1_brain)
    buffer2_brain = signal.filtfilt(b, a, buffer2_brain)
    buffer3_brain = signal.filtfilt(b, a, buffer3_brain)

    # 寻找峰值
    peaks_wav1, _ = find_peaks(buffer1_wav, height=avg_wave1, distance=fs / (clink_fs + 1))
    peaks_wav2, _ = find_peaks(buffer2_wav, height=avg_wave2, distance=fs / (clink_fs + 1))
    peaks_wav3, _ = find_peaks(buffer3_wav, height=avg_wave3, distance=fs / (clink_fs + 1))

    buffer1_brain_overlay = overlay(peaks_wav1, buffer1_brain)
    buffer2_brain_overlay = overlay(peaks_wav2, buffer2_brain)
    buffer3_brain_overlay = overlay(peaks_wav3, buffer3_brain)

    return buffer1_brain_overlay, buffer2_brain_overlay, buffer3_brain_overlay


# 将数据保存到 CSV 文件的第二列（追加模式）
def save_to_csv(buffer, file_path, column_name):
    # 如果文件已存在，读取现有数据
    if pd.io.common.file_exists(file_path):
        df = pd.read_csv(file_path)
    else:
        df = pd.DataFrame()

    # 将新数据添加到第二列
    df[column_name] = buffer

    # 保存到 CSV 文件
    df.to_csv(file_path, index=False)

# 定义音量调整函数
def adjust_volume(audio_segment, volume_change_db):
    """
    调整音频的音量。
    :param audio_segment: 输入的音频片段
    :param volume_change_db: 音量变化（分贝，dB）
    :return: 调整后的音频片段
    """
    return audio_segment + volume_change_db


if __name__ == "__main__":
    fs = 15625
    clink_fs = 11.1
    N = 7  # 最多额外多做几次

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

    # 开始播放音乐
    audio_file = "/home/nexdev/Desktop/pythonproject/pythonproject/11.1HZ_square_100db1h.wav"  # 替换为你的 WAV 文件路径
    audio = AudioSegment.from_file(audio_file)

    # 定义音量级别（分贝，dB）
    volume_levels = [0, -15, -20, -25, -30, -35, -40, -50, -55, -60, -65]  # 音量从低到高
    #
    # # 播放间隔时间（秒）
    # interval = 5
    stop_outer_loop = False  # 标志变量
    len_last = 0
    # 循环播放不同音量的音频
    for level in volume_levels:

        if stop_outer_loop:  # 检查标志变量
            break  # 打破外层循环

        print(f"Playing at volume level: {level} dB")

        # 调整音量
        adjusted_audio = adjust_volume(audio, level)

        # 将 AudioSegment 转换为 simpleaudio 可播放的格式
        raw_data = adjusted_audio.raw_data
        wave_obj = sa.WaveObject(
            raw_data,
            num_channels=adjusted_audio.channels,
            bytes_per_sample=adjusted_audio.sample_width,
            sample_rate=adjusted_audio.frame_rate
        )

        # 播放音频
        play_obj = wave_obj.play()
        print("Playback starting.")

        data = pd.read_csv(newfilepath_1)
        data = np.array(data)
        len_last = len(data[:, 2])

        # 150秒以后读取最初的文件
        startclicknum = 150
        time.sleep(startclicknum)

        # 从 Excel 文件导入脑电数据
        data_1 = pd.read_csv(newfilepath_1)
        data_2 = pd.read_csv(newfilepath_2)
        data_1 = np.array(data_1)
        data_1 = data_1[len_last:, 2]
        data_2 = np.array(data_2)
        data_2 = data_2[len_last:, 2]

        numtocount = 39 * 3 * fs
        buffer1_brain, buffer2_brain, buffer3_brain, buffer1_wav, buffer2_wav, buffer3_wav = dataspilt(numtocount, data_1, data_2)

        buffer1_brain_overlay, buffer2_brain_overlay, buffer3_brain_overlay = overlay_whole(buffer1_brain, buffer2_brain, buffer3_brain, buffer1_wav, buffer2_wav, buffer3_wav)

        clicktonextlevel = xcorrforthreedata(buffer1_brain_overlay, buffer2_brain_overlay, buffer3_brain_overlay)

        # CSV 文件路径
        csv_file_path_1 = "buffer1_data.csv"
        csv_file_path_2 = "buffer2_data.csv"
        csv_file_path_3 = "buffer3_data.csv"

        # 第一次保存
        # 获取当前音量级别
        current_level = level  # 假设 level 是当前音量级别

        # 在表头中添加音量级别信息
        header_1 = f"Buffer1_Overlay (Level: {current_level} dB)"
        header_2 = f"Buffer2_Overlay (Level: {current_level} dB)"
        header_3 = f"Buffer3_Overlay (Level: {current_level} dB)"

        # 保存数据到 CSV 文件
        save_to_csv(buffer1_brain_overlay, csv_file_path_1, header_1)
        save_to_csv(buffer2_brain_overlay, csv_file_path_2, header_2)
        save_to_csv(buffer3_brain_overlay, csv_file_path_3, header_3)

        if clicktonextlevel:
            # 打印保存信息和音量级别
            play_obj.stop()
            print(f"数据已保存到 CSV 文件。第一次就成功了 (Level: {current_level} dB), time: 0")
        else:
            for i in range(0, N):
                time.sleep(30)
                print(f"Level: {current_level} dB, reply time: {i + 1}")

                # 从 Excel 文件导入脑电数据
                data_1 = pd.read_csv(newfilepath_1)
                data_1 = np.array(data_1)
                data_1 = data_1[len_last + numtocount + 1:len_last + numtocount + 30 * fs, 2]
                data_2 = pd.read_csv(newfilepath_2)
                data_2 = np.array(data_2)
                data_2 = data_2[len_last + numtocount + 1:len_last + numtocount + 30 * fs, 2]
                numtocount = numtocount + 30 * fs

                buffer1_brain, buffer2_brain, buffer3_brain, buffer1_wav, buffer2_wav, buffer3_wav = dataspilt(30 * fs, data_1, data_2)

                buffer1_brain_overlay_reg, buffer2_brain_overlay_reg, buffer3_brain_overlay_reg = overlay_whole(buffer1_brain, buffer2_brain, buffer3_brain, buffer1_wav, buffer2_wav, buffer3_wav)

                buffer1_brain_overlay = buffer1_brain_overlay + buffer1_brain_overlay_reg
                buffer2_brain_overlay = buffer2_brain_overlay + buffer2_brain_overlay_reg
                buffer3_brain_overlay = buffer3_brain_overlay + buffer3_brain_overlay_reg

                clicktonextlevel = xcorrforthreedata(buffer1_brain_overlay, buffer2_brain_overlay, buffer3_brain_overlay)

                # 在表头中添加音量级别信息
                header_1 = f"Buffer1_Overlay (Level: {current_level} dB),time{i + 1}"
                header_2 = f"Buffer2_Overlay (Level: {current_level} dB),time{i + 1}"
                header_3 = f"Buffer3_Overlay (Level: {current_level} dB),time{i + 1}"

                # 保存数据到 CSV 文件
                save_to_csv(buffer1_brain_overlay, csv_file_path_1, header_1)
                save_to_csv(buffer2_brain_overlay, csv_file_path_2, header_2)
                save_to_csv(buffer3_brain_overlay, csv_file_path_3, header_3)

                if clicktonextlevel:
                    # 停止播放音频
                    play_obj.stop()
                    print("this is above the threshold N = ", i + 1)
                    break
                else:
                    if i == N - 1:
                        print("this is the threshold")
                        stop_outer_loop = True
                        # 停止播放音频
                        play_obj.stop()
                        break
                    continue