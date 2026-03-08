import serial
import time
import matplotlib.pyplot as plt
import numpy as np

import numpy as np

import matplotlib.pyplot as plt
plt.rcParams['font.sans-serif'] = ['SimHei']  # 设置黑体
plt.rcParams['axes.unicode_minus'] = False  # 解决负号显示问题


# 动态调整纵轴范围
def adjust_y_axis(data):
    # 取中间 80% 的数据
    mid_start = int(len(data) * 0.1)
    mid_end = int(len(data) * 0.9)
    mid_data = data[mid_start:mid_end]

    # 计算中间部分的最小值和最大值
    y_min = np.min(mid_data)
    y_max = np.max(mid_data)

    # 返回纵轴范围
    return y_min, y_max

# 读取 TXT 文件的一列数据
def read_txt_column(file_path):
    # 读取 TXT 文件
    with open(file_path, 'r') as file:
        data = [float(line.strip().rstrip(',')) for line in file if line.strip()]
    return np.array(data)

# 将不在范围内的点置零
def filter_data(data, y_min, y_max):
    # 创建一个掩码，标记不在范围内的点
    mask = (data < y_min) | (data > y_max)
    # 将不在范围内的点置零
    filtered_data = np.where(mask, 0, data)
    return filtered_data

# Min-Max 归一化到 [0, 1] 范围
def min_max_normalize(data):
    data_min = np.min(data)
    data_max = np.max(data)
    if data_max == data_min:
        return np.zeros_like(data)  # 避免除以零
    return (data - data_min) / (data_max - data_min)

# 量化到 15 位无符号整数
def quantize_to_15bit(data):
    return np.round(data * 32767).astype(int)  # 32767 是 15 位无符号整数的最大值

# 将数据写入 TXT 文件（带逗号）
def write_txt_column(file_path, data):
    # 将数据写入 TXT 文件
    with open(file_path, 'w') as file:
        for value in data:
            file.write(f"{value},\n")

def data_pre(file_path):
    # TXT 文件路径
    # file_path = 'data_.txt'  # 替换为你的 TXT 文件路径
    output_file_path = 'output.txt'  # 输出 TXT 文件路径

    # 读取 TXT 文件的一列数据
    data = read_txt_column(file_path)
    print("原始数据:")
    print(data)

    # 动态调整纵轴范围
    y_min, y_max = adjust_y_axis(data)
    print(f"纵轴范围: {y_min} 到 {y_max}")

    # 将不在范围内的点置零
    filtered_data = filter_data(data, y_min, y_max)
    print("过滤后的数据:")
    print(filtered_data)

    # Min-Max 归一化到 [0, 1] 范围
    normalized_data = min_max_normalize(filtered_data)
    print("归一化后的数据:")
    print(normalized_data)

    # 量化到 15 位无符号整数
    quantized_data = quantize_to_15bit(normalized_data)
    print("量化后的数据:")
    print(quantized_data)

    # 将量化后的数据保存为 TXT 文件（带逗号）
    write_txt_column(output_file_path, quantized_data)
    print(f"量化后的数据已保存到文件: {output_file_path}")


file_path = '22.txt'
data_pre(file_path)
# UART 配置
uart_port = '/dev/ttyUSB0'  # 替换为你的 UART 端口
baud_rate = 115200  # 波特率
timeout = 1  # 超时时间

# 打开 UART
try:
    uart = serial.Serial(uart_port, baud_rate, timeout=timeout)
    print(f"已连接到 UART 端口: {uart_port}")
except Exception as e:
    print(f"无法打开 UART 端口: {e}")
    exit()


# 设置叠加次数
variable_to_send = 3  # 不能超过4095


# 发送字符 "A"
uart.write(b'A')
print("已发送字符: A")

# 发送数据 mode
uart.write(bytes([1]))
print("已发送数据: 1")

# 发送数据 叠加次数
uart.write(bytes([variable_to_send]))
print(f"已发送数据: {variable_to_send}")

# 发送数据 是否开启滤波器
uart.write(bytes([0]))
print(f"已发送数据: {0}")

# 从 TXT 文件中读取数据并发送
txt_file_path = 'output.txt'  # 替换为你的 TXT 文件路径
try:
    with open(txt_file_path, 'r') as file:
        # 读取 TXT 文件内容
        data = file.read().strip().split(',')
        # 将数据转换为浮点数并取整
        data = [int(float(x.strip())) for x in data if x.strip()]

        # 确保数据长度为 128
        if len(data) != 128:
            print(f"TXT 文件中的数据长度不是 128，实际长度为: {len(data)}")
            exit()

        # 发送数据
        for value in data:
            # 转换为 16 位数据
            value_16bit = value & 0xFFFF  # 确保是 16 位
            # 发送低八位
            uart.write(bytes([value_16bit & 0xFF]))
            # 发送高八位
            uart.write(bytes([(value_16bit >> 8) & 0xFF]))
        print("已发送 TXT 文件中的数据")
except Exception as e:
    print(f"读取或发送 TXT 文件数据时出错: {e}")
    exit()

# 接收三个数据
received_data = []
try:
    print("开始接收数据... (收到三个数据后停止)")
    while len(received_data) < 3:
        # 读取一个字节
        byte = uart.read(1)
        if byte:
            received_data.append(byte[0])
            print(f"接收到数据: {byte[0]}")
    print("已接收三个数据，停止接收")
except Exception as e:
    print(f"接收数据时出错: {e}")

# 关闭 UART
uart.close()
print("UART 连接已关闭")


# 采样率 (Hz)
sampling_rate = 15625  # 15625 Hz

# 计算时间轴 (毫秒)
time_ms = np.arange(len(data)) / sampling_rate * 1000  # 转换为毫秒

# 可调样式参数
FONT_SIZE = 12           # 字体大小
WAVE_COLORS = ['red', 'green', 'blue']  # 三个波的显示颜色
MISSING_COLOR = 'gray'   # 缺失波的颜色
LINE_WIDTH = 4        # 波形线宽
MARKER_SIZE = 14          # 标记点大小
LEGEND_FONT_SIZE = 14    # 图例字体大小
LEGEND_COLOR = 'black'   # 图例字体颜色
GRID_ALPHA = 0.3         # 网格透明度

# 目标波峰时间 (毫秒)
TARGET_TIMES = np.array([1.5, 3.5, 5.5])  # Ⅰ、Ⅲ、Ⅴ波的参考时间
WAVE_NAMES = ['Wave Ⅰ', 'Wave Ⅲ', 'Wave Ⅴ']  # 波峰名称

# 标注接收到的索引点
def classify_wave(time_ms):
    """根据时间距离最近的参考时间分类波峰"""
    differences = np.abs(time_ms - TARGET_TIMES)
    closest_idx = np.argmin(differences)
    return closest_idx, WAVE_NAMES[closest_idx], WAVE_COLORS[closest_idx]

# 处理接收到的数据
unique_indices = list(set(received_data))  # 去重
wave_info = []  # 存储波峰信息
matched_waves = set()  # 记录已匹配的波类型

for index in unique_indices:
    if index < 128:  # 如果索引在 0-127 范围内
        time_ms = index / 15625 * 1000  # 计算时间（毫秒）
        wave_idx, wave_name, wave_color = classify_wave(time_ms)
        wave_info.append((time_ms, data[index], wave_name, wave_color))
        matched_waves.add(wave_idx)
    elif index == 128:
        print(f"接收到数据 128，不进行标注")

# 检查缺失的波
missing_waves = []
for i in range(3):  # 检查3个波(Ⅰ、Ⅲ、Ⅴ)
    if i not in matched_waves:
        missing_waves.append((WAVE_NAMES[i], f"NO {WAVE_NAMES[i]}"))

# 绘制图形
plt.figure(figsize=(10, 6))

# 首先绘制原始波形（zorder设置较低确保不被标记点遮盖）
main_plot = plt.plot(
    [i / 15625 * 1000 for i in range(len(data))],
    data,
    color='black',
    linewidth=LINE_WIDTH,
    zorder=1  # 确保波形在底层
)

# 准备图例内容（ABR波形排第一）
legend_handles = [
    plt.Line2D([0], [0],
               color='black',
               linewidth=LINE_WIDTH,
               label='ABR Waveform')  # 第一个图例项
]
legend_labels = ['ABR Waveform']

# 按目标顺序添加波峰标记
for i, target_time in enumerate(TARGET_TIMES):
    wave_name = WAVE_NAMES[i]
    wave_color = WAVE_COLORS[i]

    # 检查是否检测到该波
    matching_waves = [w for w in wave_info if w[2] == wave_name]
    if matching_waves:
        time_ms, amplitude, _, _ = matching_waves[0]
        scatter = plt.scatter(
            time_ms, amplitude,
            color=wave_color,
            s=MARKER_SIZE ** 2,
            zorder=5
        )
        legend_handles.append(scatter)
        legend_labels.append(f'{wave_name} ({time_ms:.2f} ms)')
    else:
        # 添加缺失波标记
        scatter = plt.scatter(
            [], [],
            color=MISSING_COLOR,
            s=MARKER_SIZE ** 2,
            marker='x'
        )
        legend_handles.append(scatter)
        legend_labels.append(f'NO {wave_name}')

# 应用图例（ABR波形自动排第一）
plt.legend(
    handles=legend_handles,
    labels=legend_labels,
    fontsize=LEGEND_FONT_SIZE,
    labelcolor=LEGEND_COLOR,
    framealpha=1
)
# 设置图形属性
plt.xlabel('time (ms)', fontsize=FONT_SIZE)
plt.ylabel('Amplitude (μV)', fontsize=FONT_SIZE)
plt.title('ABR - Wave Ⅰ, Wave Ⅲ, Wave Ⅴ Detect', fontsize=FONT_SIZE+2)
# plt.legend(
#     fontsize=LEGEND_FONT_SIZE,
#     # title='图例',
#     title_fontsize=LEGEND_FONT_SIZE,
#     labelcolor=LEGEND_COLOR
# )
plt.grid(alpha=GRID_ALPHA)

# 调整坐标轴范围
plt.xlim(0, 10)  # 0-10ms范围
plt.ylim(min(data)*1.1, max(data)*1.1)  # 自动调整y轴范围

plt.tight_layout()  # 自动调整布局
plt.show()

# 打印检测结果
print("\n波峰检测结果:")
for wave_name, wave_time in [(WAVE_NAMES[i], f"{TARGET_TIMES[i]}ms") for i in matched_waves]:
    print(f"检测到{wave_name}")

for wave_name, _ in missing_waves:
    print(f"未检测到{wave_name}")
