import serial
import time
import numpy as np


# UART 配置
uart_port = 'COM9'  # 替换为你的 UART 端口
baud_rate = 115200  # 波特率
timeout = 1  # 超时时间


# 生成 40 Hz 的信号数据
def generate_40hz_signal(num_points, fs):
    """
    生成 40 Hz 的正弦信号数据
    :param num_points: 数据点数
    :param fs: 采样率 (Hz)
    :return: 生成的信号数据
    """
    t = np.arange(num_points) / fs  # 时间轴
    signal = np.sin(2 * np.pi * 40 * t)  # 40 Hz 正弦信号
    return signal


def generate_38hz_signal(num_points, fs):
    """
    生成 40 Hz 的正弦信号数据
    :param num_points: 数据点数
    :param fs: 采样率 (Hz)
    :return: 生成的信号数据
    """
    t = np.arange(num_points) / fs  # 时间轴
    signal = np.sin(2 * np.pi * 38 * t)  # 40 Hz 正弦信号
    return signal

def generate_42hz_signal(num_points, fs):
    """
    生成 40 Hz 的正弦信号数据
    :param num_points: 数据点数
    :param fs: 采样率 (Hz)
    :return: 生成的信号数据
    """
    t = np.arange(num_points) / fs  # 时间轴
    signal = np.sin(2 * np.pi * 42 * t)  # 40 Hz 正弦信号
    return signal

# Min-Max 归一化到 [0, 1]
def min_max_normalize(data):
    """
    将数据归一化到 [0, 1] 范围
    :param data: 输入数据
    :return: 归一化后的数据
    """
    min_val = np.min(data)
    max_val = np.max(data)
    return (data - min_val) / (max_val - min_val)
# 生成 40 Hz 信号数据
fs = 488  # 采样率 (Hz)
signal_data = generate_40hz_signal(488, fs)  # 生成 488 个点的 40 Hz 信号
# Min-Max 归一化到 [0, 1]
signal_data = min_max_normalize(signal_data)
signal_data = (signal_data * 512).astype(np.int16)  # 转换为 16 位整数

signal_data_38 = generate_38hz_signal(488, fs)  # 生成 488 个点的 40 Hz 信号
# Min-Max 归一化到 [0, 1]
signal_data_38 = min_max_normalize(signal_data_38)
signal_data_38 = (signal_data_38 * 512).astype(np.int16)  # 转换为 16 位整数

signal_data_42 = generate_42hz_signal(488, fs)  # 生成 488 个点的 40 Hz 信号
# Min-Max 归一化到 [0, 1]
signal_data_42 = min_max_normalize(signal_data_42)
signal_data_42 = (signal_data_42 * 512).astype(np.int16)  # 转换为 16 位整数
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
# 打开 UART
try:
    uart = serial.Serial(uart_port, baud_rate, timeout=timeout)
    print(f"已连接到 UART 端口: {uart_port}")
except Exception as e:
    print(f"无法打开 UART 端口: {e}")
    exit()

# 发送字符 "A"
uart.write(b'A')
print("已发送字符: A")


# 发送数据 mode 3 4 5
uart.write(bytes([5]))
print("已发送数据: 5")


# 设置叠加次数
variable_to_send = 3  # 不能超过4095
uart.write(bytes([variable_to_send]))
print(f"已发送数据: {variable_to_send}")


# 发送数据 是否开启滤波器
uart.write(bytes([0]))
print("已发送数据: 0")



# 初始化平均数据
avg_data = [0] * 488

for j in range(10):
    # 发送 30 次数据
    avg_data = [0] * 488
    for i in range(variable_to_send):
        # 生成 488 个 16 位递增数据，从 i+1 开始
        # send_data = [(j + i + 1) for j in range(488)]
        # 每次从后延迟一个数据点开始发送
        if(j == 0 or j == 1):
            send_data = [x + j for x in np.roll(signal_data_42, -i).tolist()]  # 将 j 加到每个元素
        else:
            send_data = [x + j for x in np.roll(signal_data, -i).tolist()]  # 将 j 加到每个元素
        # 发送 488 个 16 位数据
        for value in send_data:
            value_16bit = value & 0xFFFF  # 确保是 16 位
            uart.write(bytes([value_16bit & 0xFF]))  # 发送低八位
            uart.write(bytes([(value_16bit >> 8) & 0xFF]))  # 发送高八位

        print(f"第 {i + 1} 次已发送 488 个 16 位数据")
        print("send_data", send_data)
        # 数据叠加
        avg_data = [avg_data[j] + send_data[j] for j in range(488)]
        print("avg_data", avg_data)
        # 间隔 1 秒
        time.sleep(1)

    # 计算平均值
    avg_data = [x // variable_to_send for x in avg_data]
    print("avg_data_last", avg_data)
    print("平均数据计算完成")

    # 定义参数
    fs = 488  # 采样率 (Hz)
    # frequencies = [38, 40, 42]  # 目标频率 (Hz)
    # frequencies = [36, 38, 40]  # 目标频率 (Hz)
    frequencies = [40, 42, 44]  # 目标频率 (Hz)
    Q = 10  # 量化位宽

    # # 读取 DFT 旋转因子文件
    # dft_coe_files = {
    #     38: r"twiddle_factors_38Hz.coe",  # 38 Hz 旋转因子文件
    #     40: r"twiddle_factors_40Hz.coe",  # 40 Hz 旋转因子文件
    #     42: r"twiddle_factors_42Hz.coe",  # 42 Hz 旋转因子文件
    # }
    # dft_coe_files = {
    #     36: r"twiddle_factors_36Hz.coe",  # 38 Hz 旋转因子文件
    #     38: r"twiddle_factors_38Hz.coe",  # 40 Hz 旋转因子文件
    #     40: r"twiddle_factors_40Hz.coe",  # 42 Hz 旋转因子文件
    # }
    dft_coe_files = {
        40: r"twiddle_factors_40Hz.coe",  # 38 Hz 旋转因子文件
        42: r"twiddle_factors_42Hz.coe",  # 40 Hz 旋转因子文件
        44: r"twiddle_factors_44Hz.coe",  # 42 Hz 旋转因子文件
    }
    # 加载旋转因子
    dft_coe = {}
    for freq, file_path in dft_coe_files.items():
        coe_data = read_coe_file(file_path)
        real_part, imag_part = extract_real_imag(coe_data)
        # real_part_float = quantized_to_float(real_part, Q)
        # imag_part_float = quantized_to_float(imag_part, Q)
        dft_coe[freq] = (real_part, imag_part)
    # 计算手动 DFT（38 Hz, 40 Hz, 42 Hz）
    manual_dft_results = {}
    for freq in frequencies:
        real_part, imag_part = dft_coe[freq]
        # print(f"{freq} Hz 的实部: {real_part}, 虚部: {imag_part}")
        dft_value = manual_dft(avg_data, real_part, imag_part)
        manual_dft_results[freq] = np.abs(dft_value) ** 2  # 取绝对值

    for freq in frequencies:
        print(f"{freq} Hz 的幅值 (手动 DFT): {manual_dft_results[freq]:.2f}")

    # 接收一个数据
    try:
        print("开始接收数据...")
        received_data = uart.read(1)
        if received_data:
            print(f"阈值为: {received_data[0]}")
            break
        else:
            print("未接收到数据")
            continue
    except Exception as e:
        print(f"接收数据时出错: {e}")

# 关闭 UART
uart.close()
print("UART 连接已关闭")
