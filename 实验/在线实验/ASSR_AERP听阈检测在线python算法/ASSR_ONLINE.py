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
# 配置参数
uart_port = '/dev/ttyUSB0'  # 替换为你的UART端口
# uart_port = 'COM11'  # 替换为你的UART端口
baud_rate = 115200  # 波特率
timeout = 1  # 超时时间
folder_to_watch = "/home/nexdev/EPStudio_BLEHUB0.2/Data/"  # 监视文件夹路径
# folder_to_watch = "C:\\Users\\youfei\\Desktop"
data_column = 2  # 数据所在列索引

# 用户可以修改的采样率参数
target_fs = 488  # 目标采样率（可以修改为其他值，如244, 976等）
source_fs = 15625  # 原始采样率
downsample_ratio = int(round(source_fs / target_fs))  # 自动计算下采样比例
samples_per_second = target_fs  # 每秒需要的数据点数



# 读取 COE 文件
def read_coe_file(file_path):
    with open(file_path, 'r') as f:
        lines = f.readlines()

    # 提取数据
    coe = []
    start_reading = False
    for line in lines:
        if "MEMORY_INITIALIZATION_VECTOR" in line:
            start_reading = True
            continue
        if start_reading:
            line = line.strip().rstrip(';')
            coe.extend([float(x.strip()) for x in line.split(',') if x.strip()])
    return np.array(coe)


# 提取实部和虚部
def extract_real_imag(data):
    N = len(data) // 2
    real_part = data[:N]  # 前 488 个是实部
    imag_part = data[N:]  # 后 488 个是虚部
    return real_part, imag_part


# 手动 DFT（计算指定频率点的 DFT）
def manual_dft(signal, real_part, imag_part):
    N = len(signal)
    dft_value = 0 + 0j  # 初始化 DFT 值

    for n in range(N):
        # 旋转因子
        twiddle_real = real_part[n]
        twiddle_imag = imag_part[n]
        # DFT 计算
        dft_value += signal[n] * (twiddle_real + 1j * twiddle_imag)

    return dft_value


def downsample_with_antialiasing(data, original_fs, target_fs, filter_order=4):
    """
    使用抗混叠滤波的精确下采样
    参数：
        data: 原始信号
        original_fs: 原始采样率
        target_fs: 目标采样率
        filter_order: 抗混叠滤波器阶数
    返回：
        下采样后的信号
    """
    # 计算需要的样本数
    new_num_samples = int(len(data) * target_fs / original_fs)

    # 设计抗混叠滤波器
    nyquist = target_fs / 2
    b, a = signal.butter(filter_order, nyquist, fs=original_fs, btype='lowpass')

    # 应用零相位滤波
    filtered = signal.filtfilt(b, a, data)

    # 使用scipy的resample进行精确下采样
    downsampled = signal.resample(filtered, new_num_samples)

    # 2. 添加50Hz陷波器
    notch_freq = 50.0  # 要滤除的频率 (Hz)
    quality_factor = 5.0  # 品质因数，控制带宽

    # 设计IIR陷波滤波器
    b_notch, a_notch = signal.iirnotch(notch_freq, quality_factor, target_fs)
    downsampled = signal.filtfilt(b_notch, a_notch, downsampled)  # 陷波器
    return downsampled

def folder_monitor():
    """监视文件夹并返回新文件路径"""

    class FolderHandler(FileSystemEventHandler):
        def __init__(self):
            super().__init__()
            self.newfilepath = ""
            self.stop_observing = False

        def on_created(self, event):
            if event.is_directory:
                print(f"发现新文件夹: {event.src_path}")
                current_time = datetime.datetime.now()
                formatted_time = current_time.strftime("%Y-%m-%d %H:%M:%S.%f")
                print("当前时间（精确到毫秒）：", formatted_time)
                self.newfilepath = os.path.join(event.src_path, "EP/CD_FB_FC_74_58_C9-2-2.csv")
                # self.newfilepath = "C:\\Users\\youfei\\Desktop\\2025-03-09_CP_L_th_2\\EP\\CD_FB_FC_74_58_C9-2-2.csv"
                self.stop_observing = True

    # 创建一个观察者对象
    observer = Observer()
    event_handler = FolderHandler()
    observer.schedule(event_handler, path=folder_to_watch, recursive=False)
    observer.start()

    print("等待新文件夹创建...")
    print(f"配置参数: 目标采样率={target_fs}Hz, 下采样比例=1:{downsample_ratio}")
    while not event_handler.stop_observing:
        time.sleep(0.1)

    observer.stop()
    observer.join()
    return event_handler.newfilepath


def read_and_process_data(file_path, prev_len):
    """读取并处理1秒的数据"""
    try:
        # 读取CSV文件
        data = pd.read_csv(file_path)
        data = np.array(data)
        current_len = len(data[:, data_column])  # 当前数据总长度

        # 计算需要读取的数据范围（确保只读取1秒的数据）
        start_idx = prev_len
        end_idx = start_idx + source_fs

        # 如果没有足够的新数据，返回None
        if end_idx > current_len:
            return None, prev_len

        # 获取1秒的数据
        new_data = data[start_idx:end_idx, data_column]

        # 改进的下采样方法（带抗混叠滤波）
        downsampled = downsample_with_antialiasing(new_data, source_fs, target_fs)

        # 数据转换：(数据 / 16384) * (3.0 / 200) * 1e6
        converted = (downsampled / (1 / 16384 * 3.0 / 200 * 1e6)).astype(np.int16)

        return converted, end_idx

    except Exception as e:
        print(f"读取或处理数据时出错: {e}")
        return None, prev_len


# def send_data_over_uart(uart, data):
#     """通过UART发送数据"""
#     try:
#         for value in data:
#             value_16bit = value & 0xFFFF
#             uart.write(bytes([value_16bit & 0xFF]))
#             uart.write(bytes([(value_16bit >> 8) & 0xFF]))
#         return True
#     except Exception as e:
#         print(f"发送数据时出错: {e}")
#         return False


def send_16bit_data_over_uart(uart, data):
    """
    通过UART发送16位数据（小端序：低字节在前，高字节在后）

    参数:
        uart: 已初始化的UART对象
        data: 包含16位整数的列表/数组（范围0~65535）

    返回:
        bool: 发送成功返回True，失败返回False
    """
    try:
        # 1. 数据预处理（确保是uint16类型）
        data_array = np.array(data, dtype=np.uint16)  # 强制转换为无符号16位

        # 2. 检查数据范围
        if np.any(data_array > 0xFFFF):
            raise ValueError("数据包含超出16位的值！")

        # 3. 转换为字节流（小端序）
        byte_stream = bytearray()
        for value in data_array:
            # 低8位（LSB） → 高8位（MSB）的顺序
            byte_stream.append(value & 0xFF)  # 低字节
            byte_stream.append((value >> 8) & 0xFF)  # 高字节

        # 4. 发送数据
        uart.write(byte_stream)

        # 调试信息（可选）
        print(f"已发送 {len(data)} 个16位数据 → {len(byte_stream)} 字节")
        print(f"首4字节示例: {byte_stream[:4].hex(' ')}")

        return True

    except Exception as e:
        print(f"发送失败: {e}\n"
              f"- 数据类型: {type(data[0]) if len(data) > 0 else '无数据'}\n"
              f"- 数据范围: {min(data)}~{max(data)}" if len(data) > 0 else "")
        return False

def data_transmission_cycle():
    """完整的数据传输周期"""
    # 监视文件夹获取新文件路径
    newfilepath = folder_monitor()

    try:
        overlay_data = 0
        len_last = 0  # 记录已处理的数据长度
        send_count = 0  # 记录已发送次数

        while True:
            # 读取并处理1秒的数据
            data, len_last = read_and_process_data(newfilepath, len_last)
            print("len_last", len_last)
            # 检查数据是否有效
            if data is None or len(data) == 0 or np.isnan(data).any():
                print("数据无效（空或含NaN），等待0.1秒...")
                time.sleep(0.5)
                continue
            # 检查数据长度，如果超过488则截取前488个点
            if len(data) > 488:
                print(f"数据长度({len(data)})超过488，将截取前488个点")
                data = data[:488]
            # 2. Min-Max归一化到0-32767 (15bit无符号)
            data_min = np.min(data)
            data_max = np.max(data)

            if data_max == data_min:  # 避免除以零
                data = np.zeros_like(data)
            else:
                data = ((data - data_min) / (data_max - data_min)) * 1024

            # 转换为无符号16位整数 (实际使用15bit)
            data = np.clip(data, 0, 32767).astype(np.uint16)
            print(f"已读取并处理1秒数据，准备发送第{send_count+1}次数据，(数据长度={len(data)})，(数据={data})，")
            # 发送数据
            if send_16bit_data_over_uart(uart, data):
                print(f"成功发送 {len(data)} 个数据点")
                send_count += 1
                overlay_data = overlay_data + data
                # 检查是否完成指定次数的发送
                if send_count >= variable_to_send:
                    overlay_data = overlay_data // send_count
                    print(f"已完成{variable_to_send}次数据发送，计算dft 38 40 42...")
                    # 定义参数
                    frequencies = [38, 40, 42]  # 目标频率 (Hz)

                    # 读取 DFT 旋转因子文件
                    dft_coe_files = {
                        38: r"twiddle_factors_38Hz.coe",  # 38 Hz 旋转因子文件
                        40: r"twiddle_factors_40Hz.coe",  # 40 Hz 旋转因子文件
                        42: r"twiddle_factors_42Hz.coe",  # 42 Hz 旋转因子文件
                    }
                    # 加载旋转因子
                    dft_coe = {}
                    for freq, file_path in dft_coe_files.items():
                        coe_data = read_coe_file(file_path)
                        real_part, imag_part = extract_real_imag(coe_data)
                        dft_coe[freq] = (real_part, imag_part)
                    # 计算手动 DFT（38 Hz, 40 Hz, 42 Hz）
                    manual_dft_results = {}
                    for freq in frequencies:
                        real_part, imag_part = dft_coe[freq]
                        dft_value = manual_dft(overlay_data, real_part, imag_part)
                        manual_dft_results[freq] = np.abs(dft_value) ** 2  # 取绝对值

                    for freq in frequencies:
                        print(f"{freq} Hz 的幅值 (手动 DFT): {manual_dft_results[freq]:.2f}")

                    # 尝试接收数据
                    print(f"已完成{variable_to_send}次数据发送，等待接收数据...")
                    start_time = time.time()
                    received_data = bytearray()
                    while time.time() - start_time < 2:  # 等待2秒
                        if uart.in_waiting > 0:
                            received_data.extend(uart.read(uart.in_waiting))
                            if len(received_data) >= 1:  # 至少收到1字节
                                break
                        time.sleep(0.01)

                    # uart.close()
                    if len(received_data) > 0:
                        print(f"成功接收到数据: {received_data[0]}")
                        return False  # 表示成功接收
                    else:
                        print("未接收到数据，按回车键重新启动或Ctrl+C退出...")
                        return True  # 表示需要重试
                else:
                    time.sleep(1)
            else:
                print("数据没有发送成功！！！！！！！！！！！！！！！！！！！！！！！！！！！！！！")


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
    # 初始化UART
    try:
        uart = serial.Serial(uart_port, baud_rate, timeout=timeout)
        print(f"已连接到UART端口: {uart_port}")
    except Exception as e:
        print(f"无法打开UART端口: {e}")
    # 发送初始命令
    uart.write(b'A')
    print("已发送字符: A")
    uart.write(bytes([3]))
    print("已发送数据: 1")
    # 设置叠加次数
    variable_to_send = 30
    uart.write(bytes([variable_to_send]))
    print(f"已发送叠加次数: {variable_to_send}")
    # 发送数据 是否开启滤波器
    uart.write(bytes([0]))
    print("已发送数据: 1")
    try:
        main()
    except KeyboardInterrupt:
        print("程序被用户中断")
    finally:
        print("程序结束")
