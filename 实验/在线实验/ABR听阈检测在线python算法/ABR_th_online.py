import serial
import time
import numpy as np
import pandas as pd
import os
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler
import datetime
import matplotlib.pyplot as plt
from scipy import signal
from scipy.signal import find_peaks


# 配置参数
uart_port = '/dev/ttyUSB0'  # 替换为你的UART端口
# uart_port = 'COM11'  # 替换为你的UART端口
baud_rate = 115200  # 波特率
timeout = 1  # 超时时间
folder_to_watch = "/home/nexdev/EPStudio_BLEHUB0.2/Data/"  # 监视文件夹路径
# folder_to_watch = "C:\\Users\\youfei\\Desktop"
data_column = 2  # 数据所在列索引
fs = 15625
clink_fs = 11.1
global len_last


# 滤波找峰值，平均叠加
def overlay_whole(newfilepath_1, newfilepath_2, len_of_peak):
    # # 读取CSV文件
    # data_1 = pd.read_csv(newfilepath_1)
    # data_2 = pd.read_csv(newfilepath_2)
    # data_1 = np.array(data_1)
    # buffer1_brain = data_1[:, 2]
    # # print("buffer1_brain", buffer1_brain)
    # data_2 = np.array(data_2)
    # buffer1_wav = data_2[:, 2]
    # print("buffer1_wav", buffer1_wav)
    def fast_load_col(filepath, col_idx):
        """极速列读取方案（比原版快10倍+）"""
        try:
            # 使用pandas的C引擎+指定列（最快方法）
            return pd.read_csv(
                filepath,
                usecols=[col_idx],
                dtype=float,  # 指定数据类型加速
                engine='c',  # 使用C引擎
                header=None,  # 无表头
                skipfooter=1  # 跳过最后一行
            ).values.flatten()
        except Exception as e:
            print(f"快速读取失败，回退到安全模式: {e}")
            return safe_load_col(filepath, col_idx)  # 回退到原方法

    def safe_load_col(filepath, col_idx):
        """安全读取指定列，自动少读一行"""
        try:
            # 先获取总行数
            with open(filepath) as f:
                total_lines = sum(1 for _ in f)

            # 读取前n-1行的指定列
            data = np.loadtxt(filepath, delimiter=',',
                              usecols=(col_idx,),
                              max_rows=total_lines - 1)  # 关键修改：少读一行
            return data
        except Exception as e:
            print(f"文件 {filepath} 读取错误: {str(e)}")
            return None
    test_time3 = time.time()
    buffer1_brain = fast_load_col(newfilepath_1, 2)
    buffer1_wav = fast_load_col(newfilepath_2, 2)
    test_time4 = time.time()
    print("文件加加载数据时间",test_time4 - test_time3)
    if buffer1_brain is None or buffer1_wav is None:
        return False

    # # 2. 数据验证
    # if len(buffer1_brain) != len(buffer1_wav):
    #     print(f"数据长度不匹配: 脑电{len(buffer1_brain)} != 音频{len(buffer1_wav)}")
    #     return False

    # buffer1_brain = np.loadtxt(newfilepath_1, delimiter=',', usecols=(2,))
    # buffer1_wav = np.loadtxt(newfilepath_2, delimiter=',', usecols=(2,))
    # 2. 计算要检查的数据范围（最多10秒）
    start_idx = len_of_peak * fs
    max_check_samples = 10 * fs  # 最多检查10秒数据
    end_idx = min(start_idx + max_check_samples, len(buffer1_wav), len(buffer1_brain))
    if (len_of_peak > 300):
        # print("buffer1_wav", buffer1_wav)
        # print("buffer1_brain", buffer1_brain)
        # 对音频数据进行简单处理
        avg_wave1 = 0.6 * (max(buffer1_wav) - min(buffer1_wav)) + min(buffer1_wav)

        # 对脑电数据滤波
        # 设计滤波器
        order = 4
        low = 100
        high = 2000
        b, a = signal.butter(order, [low, high], btype='band', fs=fs)
        # 应用零相移滤波
        buffer1_brain = signal.filtfilt(b, a, buffer1_brain)

        # 2. 添加50Hz陷波器
        notch_freq = 50.0  # 要滤除的频率 (Hz)
        quality_factor = 5.0  # 品质因数，控制带宽

        # 设计IIR陷波滤波器
        b_notch, a_notch = signal.iirnotch(notch_freq, quality_factor, fs)
        buffer1_brain = signal.filtfilt(b_notch, a_notch, buffer1_brain)  # 陷波器
        # buffer1_brain = buffer1_brain * 64
        # 数据转换：(数据 / 16384) * (3.0 / 200) * 1e6
        # buffer1_brain = (buffer1_brain / (1 / 16384 * 3.0 / 200 * 1e6)).astype(np.int16)
        # 寻找峰值
        peaks_wav1, _ = find_peaks(buffer1_wav, height=avg_wave1, distance=fs / (clink_fs + 1))
        len_of_peak = len(peaks_wav1)
        # print("len_of_peak", len_of_peak)
        # print("peaks_wav1", peaks_wav1)
        # print("buffer1_brain", buffer1_brain)
        return len_of_peak, peaks_wav1, buffer1_brain
    elif all(isinstance(x, (np.int16, np.int64, float)) for x in buffer1_wav[start_idx:end_idx]) \
            and all(isinstance(x, (np.int16, np.int64, float)) for x in buffer1_brain[start_idx:end_idx]):
        # print("buffer1_wav", buffer1_wav)
        # print("buffer1_brain", buffer1_brain)
        # 对音频数据进行简单处理
        avg_wave1 = 0.6 * (max(buffer1_wav) - min(buffer1_wav)) + min(buffer1_wav)

        # 对脑电数据滤波
        # 设计滤波器
        order = 4
        low = 100
        high = 2000
        b, a = signal.butter(order, [low, high], btype='band', fs=fs)
        # 应用零相移滤波
        buffer1_brain = signal.filtfilt(b, a, buffer1_brain)
        # 2. 添加50Hz陷波器
        notch_freq = 50.0  # 要滤除的频率 (Hz)
        quality_factor = 5.0  # 品质因数，控制带宽

        # 设计IIR陷波滤波器
        b_notch, a_notch = signal.iirnotch(notch_freq, quality_factor, fs)
        buffer1_brain = signal.filtfilt(b_notch, a_notch, buffer1_brain)  # 陷波器
        # buffer1_brain = buffer1_brain * 200
        # 数据转换：(数据 / 16384) * (3.0 / 200) * 1e6
        # buffer1_brain = (buffer1_brain / (1 / 16384 * 3.0 / 200 * 1e6)).astype(np.int16)
        # 寻找峰值
        peaks_wav1, _ = find_peaks(buffer1_wav, height=avg_wave1, distance=fs / (clink_fs + 1))
        len_of_peak = len(peaks_wav1)
        # print("len_of_peak", len_of_peak)
        # print("peaks_wav1", peaks_wav1)
        # print("buffer1_brain", buffer1_brain)
        return len_of_peak, peaks_wav1, buffer1_brain
    else:
        return False


def folder_monitor():
    """监视文件夹并返回两个文件路径的元组"""

    class FolderHandler(FileSystemEventHandler):
        def __init__(self):
            super().__init__()
            self.filepath_1 = ""
            self.filepath_2 = ""
            self.stop_observing = False
            self.retry_count = 0
            self.max_retries = 10  # 最大重试次数

        def on_created(self, event):
            if event.is_directory:
                print(f"\n发现新文件夹: {event.src_path}")
                current_time = datetime.datetime.now()
                print("检测时间:", current_time.strftime("%Y-%m-%d %H:%M:%S.%f"))

                # 构建文件路径（增加路径标准化处理）
                base_path = os.path.normpath(event.src_path)
                self.filepath_1 = os.path.join(base_path, "EP/CD_FB_FC_74_58_C9-2-2.csv")
                self.filepath_2 = os.path.join(base_path, "EP/CD_FB_FC_74_58_C9-3-3.csv")

                print("构建路径1:", self.filepath_1)
                print("构建路径2:", self.filepath_2)

                # 增加重试机制
                while self.retry_count < self.max_retries:
                    try:
                        # 显式检查文件是否存在（增加权限检查）
                        if all(os.access(p, os.R_OK) for p in [self.filepath_1, self.filepath_2]):
                            print("文件验证成功！")
                            self.stop_observing = True
                            break
                        else:
                            print(f"重试 {self.retry_count + 1}/{self.max_retries}: 文件未就绪...")
                            time.sleep(1)  # 每次等待1秒
                            self.retry_count += 1
                    except Exception as e:
                        print(f"路径访问异常: {str(e)}")
                        break

                if not self.stop_observing:
                    print("错误：最终未检测到目标文件！")
                    print("可能原因：")
                    print(f"1. 文件路径不存在: {self.filepath_1}")
                    print(f"2. 文件权限不足（当前用户: {os.getlogin()})")
                    print(f"3. EP/ 子目录未正确创建")

    # 观察者设置
    observer = Observer()
    event_handler = FolderHandler()
    observer.schedule(event_handler, path=folder_to_watch, recursive=False)
    observer.start()

    try:
        print(f"监视中: {folder_to_watch}")
        while not event_handler.stop_observing:
            time.sleep(0.5)
    finally:
        observer.stop()
        observer.join()

    return event_handler.filepath_1, event_handler.filepath_2


# def send_data_over_uart(uart, data):
#     """
#     通过UART发送16位数据（小端序：低字节在前，高字节在后）
#
#     参数:
#         uart: 已初始化的UART对象
#         data: 包含16位整数的列表/数组（范围0~65535）
#
#     返回:
#         bool: 发送成功返回True，失败返回False
#     """
#     try:
#         # 1. 数据预处理（确保是uint16类型）
#         data_array = np.array(data, dtype=np.uint16)  # 强制转换为无符号16位
#
#         # 2. 检查数据范围
#         if np.any(data_array > 0xFFFF):
#             raise ValueError("数据包含超出16位的值！")
#
#         # 3. 转换为字节流（小端序）
#         byte_stream = bytearray()
#         for value in data_array:
#             # 低8位（LSB） → 高8位（MSB）的顺序
#             byte_stream.append(value & 0xFF)  # 低字节
#             byte_stream.append((value >> 8) & 0xFF)  # 高字节
#
#         # 4. 发送数据
#         uart.write(byte_stream)
#
#         # 调试信息（可选）
#         print(f"已发送 {len(data)} 个16位数据 → {len(byte_stream)} 字节")
#         print(f"首4字节示例: {byte_stream[:4].hex(' ')}")
#
#         return True
#
#     except Exception as e:
#         print(f"发送失败: {e}\n"
#               f"- 数据类型: {type(data[0]) if len(data) > 0 else '无数据'}\n"
#               f"- 数据范围: {min(data)}~{max(data)}" if len(data) > 0 else "")
#         return False
def send_data_over_uart(uart, data):
    """批量发送优化版"""
    # 预转换所有数据
    data_array = np.asarray(data, dtype=np.uint16)
    if data_array.size == 0:
        return False

    # 一次性转换字节（比循环快10倍）
    byte_stream = data_array.astype('<u2').tobytes()  # 小端序直接转换

    # 分块发送（避免缓冲区溢出）
    chunk_size = 512  # 根据UART缓冲区调整
    for i in range(0, len(byte_stream), chunk_size):
        uart.write(byte_stream[i:i + chunk_size])

    return True
a = 1
def data_transmission_cycle():
    """完整的数据传输周期"""
    # 监视文件夹获取新文件路径
    newfilepath_1, newfilepath_2 = folder_monitor()
    print(f"地址1：{newfilepath_1} 地址2：{newfilepath_2}")
    test_time = time.time()
    # newfilepath_2 = folder_monitor()
    try:
        len_last = 0
        send_count_1 = 0  # 记录已发送次数
        send_count_2 = 0  # 记录已发送次数
        start_time = 0
        averaged_data = np.zeros((3, 128), dtype=float)
        result = False
        # averaged_data_last = np.zeros((3, 128), dtype=float)
        while True:
            test_time_2 = time.time()
            # 读取并处理1秒的数据
            if ((test_time_2 - test_time) // 30 > start_time and (test_time_2 - test_time) > 30):
                result = overlay_whole(newfilepath_1, newfilepath_2, len_last)
            # else :
                start_time = (test_time_2 - test_time) // 30
                print("start_time", start_time)
            # print("读取数据使用时间", test_time_2 - test_time)
            if not result:  # 如果返回 False
                print(f"数据不够，继续等待")
                time.sleep(1 / 11.1)
                continue  # 跳过后续处理
            else:
                len_of_peak, peaks_wav1, buffer1_brain = result
            print("len_of_peak", len_of_peak)
            print("len_last", len_last)

            # print("peaks_wav1", peaks_wav1)
            # # 打印切片数据的类型信息
            # print("buffer1_brain 切片数据类型:", type(buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]))
            # print("buffer1_brain 切片元素类型示例:", type(buffer1_brain[peaks_wav1[len_last]]))
            # print("buffer1_brain 数组类型:",
            #       buffer1_brain.dtype if hasattr(buffer1_brain, 'dtype') else "Not a numpy array")
            #
            # # 打印peaks_wav1的类型信息
            # print("peaks_wav1 类型:", type(peaks_wav1))
            # print("peaks_wav1 元素类型示例:", type(peaks_wav1[0]))
            # print("peaks_wav1 数组类型:", peaks_wav1.dtype if hasattr(peaks_wav1, 'dtype') else "Not a numpy array")
            if len_of_peak > len_last:
                # if all(isinstance(x, (np.int16, np.int64, float)) for x in peaks_wav1[len_last:]) \
                #         and all(isinstance(x, (np.int16, np.int64, float)) for x in buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last]+128]):
                if(a == 1):
                    # print("buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last]+128]",
                    #       buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128])
                    print("peaks_wav1, buffer1_brain都是数字，继续处理")
                    if (peaks_wav1[len_last] + 128 < len(buffer1_brain)):
                        print("新数据足够，可以发送")
                        # 2. Min-Max归一化到0-32767 (15bit无符号)
                        data_min = np.min(buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128])
                        data_max = np.max(buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128])

                        if data_max == data_min:  # 避免除以零
                            buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128] = \
                                np.zeros_like(buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128])
                        else:
                            buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128] = \
                                ((buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128] - data_min) / (data_max - data_min)) * 64
                        buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128] = \
                            (buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128] / (1 / 16384 * 3.0 / 200 * 1e6)).astype(np.int16)
                        # buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                        # 发送数据
                        if send_data_over_uart(uart, buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]):
                            print(
                                f"成功第{send_count_1 + 1}次发送 {len(buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128])} 个数据点,"
                                f"数据是{buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]}")
                            if ((send_count_1 // variable_to_send_1) == 0 and (send_count_1 < 3 * variable_to_send_1)):
                                averaged_data[0] = averaged_data[0] + \
                                                   buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                                # print(f"averaged_data[0]累加: {averaged_data[0]} ")
                                print(f"averaged_data[0]累加:")
                            elif ((send_count_1 // variable_to_send_1) == 1 and (send_count_1 < 3 * variable_to_send_1)):
                                averaged_data[1] = averaged_data[1] + \
                                                   buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                                # print(f"averaged_data[1]累加: {averaged_data[1]} ")
                                print(f"averaged_data[1]累加: ")
                            elif ((send_count_1 // variable_to_send_1) == 2 and (send_count_1 < 3 * variable_to_send_1)):
                                averaged_data[2] = averaged_data[2] + \
                                                   buffer1_brain[peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                                # print(f"averaged_data[2]累加: {averaged_data[2]} ")
                                print(f"averaged_data[2]累加: ")
                            len_last += 1
                            send_count_1 += 1
                            # 检查是否完成指定次数的发送
                            # if send_count_1 >= 3 * variable_to_send_1:
                            if send_count_1 == 3 * variable_to_send_1 or (send_count_1 - 3 * variable_to_send_1) % (3 * variable_to_send_2) == 0:
                                print(f"已完成{3 * variable_to_send_1}次数据发送，等待接收数据...")
                                # 计算相关性和最大值索引
                                corr_0 = np.correlate(averaged_data[0] // (send_count_2 / 3 + variable_to_send_1),
                                                      averaged_data[1] // (send_count_2 / 3 + variable_to_send_1),
                                                      mode='full')
                                corr_1 = np.correlate(averaged_data[0] // (send_count_2 / 3 + variable_to_send_1),
                                                      averaged_data[2] // (send_count_2 / 3 + variable_to_send_1),
                                                      mode='full')
                                corr_2 = np.correlate(averaged_data[1] // (send_count_2 / 3 + variable_to_send_1),
                                                      averaged_data[2] // (send_count_2 / 3 + variable_to_send_1),
                                                      mode='full')
                                max_corr_index_0 = np.argmax(corr_0)
                                max_corr_index_1 = np.argmax(corr_1)
                                max_corr_index_2 = np.argmax(corr_2)
                                index_0 = np.abs(max_corr_index_0 - 127)
                                index_1 = np.abs(max_corr_index_1 - 127)
                                index_2 = np.abs(max_corr_index_2 - 127)
                                print(f"index_0: {index_0}")
                                print(f"index_1: {index_1}")
                                print(f"index_2: {index_2}")
                                time.sleep(1)
                                byte = uart.read(1)
                                if byte:
                                    received_data = byte[0]
                                    # # 计算相关性和最大值索引
                                    # corr_0 = np.correlate(averaged_data[0] // (send_count_2 / 3 + variable_to_send_1),
                                    #                       averaged_data[1] // (send_count_2 / 3 + variable_to_send_1),
                                    #                       mode='full')
                                    # corr_1 = np.correlate(averaged_data[0] // (send_count_2 / 3 + variable_to_send_1),
                                    #                       averaged_data[2] // (send_count_2 / 3 + variable_to_send_1),
                                    #                       mode='full')
                                    # corr_2 = np.correlate(averaged_data[1] // (send_count_2 / 3 + variable_to_send_1),
                                    #                       averaged_data[2] // (send_count_2 / 3 + variable_to_send_1),
                                    #                       mode='full')
                                    # max_corr_index_0 = np.argmax(corr_0)
                                    # max_corr_index_1 = np.argmax(corr_1)
                                    # max_corr_index_2 = np.argmax(corr_2)
                                    # index_0 = np.abs(max_corr_index_0 - 127)
                                    # index_1 = np.abs(max_corr_index_1 - 127)
                                    # index_2 = np.abs(max_corr_index_2 - 127)
                                    # print(f"index_0: {index_0}")
                                    # print(f"index_1: {index_1}")
                                    # print(f"index_2: {index_2}")
                                    print(f"接收到数据: {received_data}")
                                    if (received_data == 100):
                                        print("请播放下一分贝声音")
                                        return True
                                    elif (received_data != 100):
                                        # 关闭 UART
                                        uart.close()
                                        print("UART 连接已关闭")
                                        print(f"阈值是{received_data + 10}dB")
                                        return False
                                # elif received_data is None:
                                else:
                                    print("未接收到数据，持续叠加")
                                    if (send_count_2 < 3 * 6 * variable_to_send_2):
                                        if ((send_count_2 // variable_to_send_2) == 0 or
                                            (send_count_2 // variable_to_send_2) == 3 or
                                            (send_count_2 // variable_to_send_2) == 6 or
                                            (send_count_2 // variable_to_send_2) == 9 or
                                            (send_count_2 // variable_to_send_2) == 12 or
                                            (send_count_2 // variable_to_send_2) == 15):
                                            averaged_data[0] = averaged_data[0] + \
                                                               buffer1_brain[
                                                               peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                                            print(f"averaged_data[0]累加: {averaged_data[0]} ")
                                        elif ((send_count_2 // variable_to_send_2) == 1 or
                                                (send_count_2 // variable_to_send_2) == 4 or
                                                (send_count_2 // variable_to_send_2) == 7 or
                                                (send_count_2 // variable_to_send_2) == 10 or
                                                (send_count_2 // variable_to_send_2) == 13 or
                                                (send_count_2 // variable_to_send_2) == 16):
                                            averaged_data[1] = averaged_data[1] + \
                                                               buffer1_brain[
                                                               peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                                            print(f"averaged_data[1]累加: {averaged_data[1]} ")
                                        elif ((send_count_2 // variable_to_send_2) == 2 or
                                              (send_count_2 // variable_to_send_2) == 5 or
                                              (send_count_2 // variable_to_send_2) == 8 or
                                              (send_count_2 // variable_to_send_2) == 11 or
                                              (send_count_2 // variable_to_send_2) == 14 or
                                              (send_count_2 // variable_to_send_2) == 17):
                                            averaged_data[2] = averaged_data[2] + \
                                                               buffer1_brain[
                                                               peaks_wav1[len_last]:peaks_wav1[len_last] + 128]
                                            print(f"averaged_data[2]累加: {averaged_data[2]} ")
                                        send_count_2 += 1
                                        if (send_count_2 % (3 * variable_to_send_2) == 0):
                                            # 计算相关性和最大值索引
                                            corr_0 = np.correlate(averaged_data[0] // (send_count_2 / 3 + variable_to_send_1), averaged_data[1] // (send_count_2 / 3 + variable_to_send_1), mode='full')
                                            corr_1 = np.correlate(averaged_data[0] // (send_count_2 / 3 + variable_to_send_1), averaged_data[2] // (send_count_2 / 3 + variable_to_send_1), mode='full')
                                            corr_2 = np.correlate(averaged_data[1] // (send_count_2 / 3 + variable_to_send_1), averaged_data[2] // (send_count_2 / 3 + variable_to_send_1), mode='full')
                                            max_corr_index_0 = np.argmax(corr_0)
                                            max_corr_index_1 = np.argmax(corr_1)
                                            max_corr_index_2 = np.argmax(corr_2)
                                            index_0 = np.abs(max_corr_index_0 - 127)
                                            index_1 = np.abs(max_corr_index_1 - 127)
                                            index_2 = np.abs(max_corr_index_2 - 127)
                                            print(f"index_0: {index_0}")
                                            print(f"index_1: {index_1}")
                                            print(f"index_2: {index_2}")
                                            # time.sleep(0.1)
                                            byte = uart.read(1)
                                            if byte:
                                                received_data = byte[0]
                                                print(f"接收到数据: {received_data}")
                                                if (received_data == 100):
                                                    print("请播放下一分贝声音")
                                                    return True
                                                elif (received_data != 100):
                                                    # 关闭 UART
                                                    uart.close()
                                                    print("UART 连接已关闭")
                                                    print(f"阈值是{received_data + 10}dB")
                                                    return False
                                        # time.sleep(1 / 11.1)
                                        continue
                                    else:
                                        # time.sleep(0.1)
                                        byte = uart.read(1)
                                        # if byte:
                                        #     received_data = byte[0]
                                        #     print(f"接收到数据: {received_data}")
                                        #     if (received_data == 100):
                                        #         print("请播放下一分贝声音")
                                        #         return True
                                        #     elif (received_data != 100):
                                        #         # 关闭 UART
                                        #         uart.close()
                                        #         print("UART 连接已关闭")
                                        #         print(f"阈值是{received_data + 10}dB")
                                        #         return False
                                        # else:
                                        #     return False
                        else:
                            print("没有发送成功")
                    else:
                        print("没有足够的新数据，等待0.1秒后重试...")
                        time.sleep(1 / 11.1)
                    continue
                else:
                    print("data_1 data_2数据包含非数字，等待 1 秒后重试")
                    time.sleep(1 / 11.1)
                    continue
        else:
            print("没有足够的新数据，等待0.1秒后重试...")
            time.sleep(1 / 11.1)

    except Exception as e:
        print(f"数据传输过程中出错: {e}")
        uart.close()
        return False


def main():
    """主程序，等待用户输入后重新启动"""
    while True:
        print("\n" + "=" * 50)
        print("启动新的数据传输周期")
        print("=" * 50 + "\n")

        success = data_transmission_cycle()

        if success:
            user_input = input("输入 '111' 重新启动程序，其他输入退出: ")
            if user_input == "111":
                continue  # 继续循环，相当于重启
            else:
                print("退出程序！")
                break  # 退出循环
        else:
            print("程序成功完成！")
            break


if __name__ == "__main__":

    # len_last = 0  # 记录已处理的数据长度
    # 初始化UART
    try:
        uart = serial.Serial(uart_port, baud_rate, timeout=timeout)
        print(f"已连接到UART端口: {uart_port}")
    except Exception as e:
        print(f"无法打开UART端口: {e}")


    # 发送字符 "A"
    uart.write(b'A')
    print("已发送字符: A")

    # 发送数据 mode
    uart.write(bytes([2]))
    print("已发送数据: 1")

    # 设置叠加次数一开始
    variable_to_send_1 = 1  # 330
    # variable_to_send_1 = 2  # 550
    # variable_to_send_1 = 3  # 30
    uart.write(bytes([variable_to_send_1]))
    print(f"已发送数据: {variable_to_send_1}")
    if(variable_to_send_1 == 1):
        variable_to_send_1 = 330
    elif(variable_to_send_1 == 2):
        variable_to_send_1 = 550
    elif(variable_to_send_1 == 3):
        variable_to_send_1 = 10
    # 设置叠加次数后续加
    variable_to_send_2 = 1  # 110
    # variable_to_send_2 = 2  # 220
    # variable_to_send_2 = 3  # 10
    uart.write(bytes([variable_to_send_2]))
    print(f"已发送数据: {variable_to_send_2}")
    if(variable_to_send_2 == 1):
        variable_to_send_2 = 110
    elif(variable_to_send_2 == 2):
        variable_to_send_2 = 220
    elif(variable_to_send_2 == 3):
        variable_to_send_2 = 10

    # 发送数据 最多叠加多少轮次N
    N = 6
    uart.write(bytes([N]))
    print("已发送数据: N", N)

    # 发送数据 阈值为多大L
    L = 7
    uart.write(bytes([L]))
    print("已发送数据: N", L)

    # 发送数据 是否开启滤波器
    uart.write(bytes([1]))
    print("已发送数据: 1")
    try:
        main()
    except KeyboardInterrupt:
        print("程序被用户中断")
    finally:
        print("程序结束")
