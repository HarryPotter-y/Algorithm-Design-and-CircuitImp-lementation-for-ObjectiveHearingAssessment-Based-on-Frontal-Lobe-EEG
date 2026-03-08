import serial
import time
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.ticker import MultipleLocator
from matplotlib import rcParams


# UART 配置
uart_port = 'COM11'  # 替换为你的 UART 端口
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
variable_to_send = 1  # 叠加30次
# variable_to_send = 2  # 叠加400次
# variable_to_send = 3  # 叠加1024次
# variable_to_send = 3  # 叠加2000次

# 发送字符 "A"
uart.write(b'A')
print("已发送字符: A")

# 发送数据 1 表示mode1
uart.write(bytes([1]))
print("已发送数据: 1")

# 发送数据 variable_to_send 表示平均叠加多少次
uart.write(bytes([variable_to_send]))
print(f"已发送数据: {variable_to_send}")

# 发送数据 1 表示开启滤波器，否则表示不开滤波器
uart.write(bytes([0]))
print(f"已发送数据: {0}")

# 从 TXT 文件中读取数据并发送
txt_file_path = "C:\\Users\\youfei\\Desktop\\test\\22.txt"  # 替换为你的 TXT 文件路径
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

# 设置中文字体
rcParams['font.sans-serif'] = ['SimHei']  # 使用黑体显示中文
rcParams['axes.unicode_minus'] = False  # 解决负号显示问题

# UART配置部分保持不变...

plt.figure(figsize=(12, 6), dpi=120)  # 更大的画布和更高分辨率

# 创建主图
ax = plt.subplot(111)

# 绘制ABR数据曲线
line = ax.plot(time_ms, data,
               label='ABR波形',
               color='#1f77b4',  # 更专业的蓝色
               linewidth=6,  # 增大线宽
               alpha=0.8)

# 标注接收到的索引点
marker_styles = ['o', 's', 'D']  # 圆形、方形、菱形标记
marker_colors = ['#ff7f0e', '#2ca02c', '#d62728']  # 橙色、绿色、红色

# 获取当前y轴范围用于标注位置计算
y_range = max(data) - min(data)

for i, index in enumerate(received_data):
    if index < 128:
        point_time = index / 15625 * 1000
        point_value = data[index]

        # 绘制标记点
        wave_labels = ['Ⅰ波', 'Ⅲ波', 'Ⅴ波']  # 定义波形的标签
        ax.scatter(point_time, point_value,
                   color=marker_colors[i],
                   marker=marker_styles[i],
                   s=150,  # 缩小标记大小
                   zorder=5,  # 确保标记在最上层
                   edgecolors='black',
                   linewidths=3,  # 增大标记边缘线宽
                   label=f'{wave_labels[i]} ({point_time:.1f}ms)')

        # 添加图例并设置字体大小
        legend = ax.legend(loc='upper right',
                           framealpha=1,
                           prop={'size': 28})  # 增大图例字体大小

        # 设置图例边框样式
        legend.get_frame().set_edgecolor('black')
        legend.get_frame().set_linewidth(3)  # 增大图例边框线宽

        # 智能调整标注位置，确保不超出图形范围
        text_offset_x = 15 if point_time < max(time_ms) - 2 else -80  # 如果靠近右边界则向左偏移
        text_offset_y = 30 + 15 * i
        if point_value + text_offset_y / 100 * y_range > max(data) + y_range * 0.1:  # 如果标注会超出上边界
            text_offset_y = -30 - 15 * i  # 改为向下标注

        # 添加标注线
        ax.annotate(f'{point_time:.1f}ms',
                    xy=(point_time, point_value),
                    xytext=(text_offset_x, text_offset_y),
                    textcoords='offset points',
                    arrowprops=dict(arrowstyle="->",
                                    color=marker_colors[i],
                                    linewidth=3,
                                    connectionstyle="arc3,rad=-0.2"),
                    bbox=dict(boxstyle="round",
                              facecolor=marker_colors[i],
                              alpha=0.3),
                    fontsize=20)  # 增大标注文字字体

# 设置图表样式
ax.set_xlabel('时间 (ms)', fontsize=24, fontweight='bold')  # 增大字体大小
ax.set_ylabel('振幅 (μV)', fontsize=24, fontweight='bold')  # 增大字体大小
ax.set_title('听觉脑干反应(ABR)波形 - Ⅰ、Ⅲ、Ⅴ波标记',
             fontsize=28, fontweight='bold', pad=30)  # 增大标题字体

# 设置网格和刻度
ax.grid(True, which='both', linestyle='--', linewidth=2, alpha=0.7)
ax.xaxis.set_major_locator(MultipleLocator(1))  # 每1ms主刻度
ax.xaxis.set_minor_locator(MultipleLocator(0.2))  # 每0.2ms次刻度

# 移除y轴刻度
ax.set_yticks([])  # 这行代码移除了y轴的所有刻度

# 设置坐标轴范围
ax.set_xlim([0, max(time_ms) + 0.5])
ax.set_ylim([min(data) - y_range * 0.1, max(data) + y_range * 0.1])  # 上下留10%边距

# 添加图例
legend = ax.legend(loc='upper right', framealpha=1)
legend.get_frame().set_edgecolor('black')
legend.get_frame().set_linewidth(3)  # 增大图例边框线宽
# 添加图例并设置字体大小
legend = ax.legend(loc='upper right', framealpha=1, prop={'size': 18})  # 图例字体大小设为28

# 添加背景色和边框
ax.set_facecolor('#f8f8f8')
for spine in ax.spines.values():
    spine.set_edgecolor('#333333')
    spine.set_linewidth(1.5)

# # 添加水印和说明文本
# plt.figtext(0.5, 0.01, '实验数据 - ABR波形分析',
#             ha='center', va='bottom', fontsize=12, color='gray', alpha=0.7)

# 调整布局
plt.tight_layout()

# 显示图表
plt.show()