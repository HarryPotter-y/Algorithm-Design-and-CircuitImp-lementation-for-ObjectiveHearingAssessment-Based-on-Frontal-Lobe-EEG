import serial
import time
import numpy as np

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


# 发送字符 "A"
uart.write(b'A')
print("已发送字符: A")

# 发送数据 mode
uart.write(bytes([2]))
print("已发送数据: 2")

# 发送数据 叠加次数
variable_to_send_1 = 1 #330
# variable_to_send_1 = 2#550
# variable_to_send_1 = 3#10
uart.write(bytes([variable_to_send_1]))
print("已发送数据: variable_to_send_1")
if (variable_to_send_1 == 1):
    variable_to_send_1 = 330
elif (variable_to_send_1 == 2):
    variable_to_send_1 = 550
elif (variable_to_send_1 == 3):
    variable_to_send_1 = 10

variable_to_send_2 = 1   # 110
# variable_to_send_2 = 2 # 220
# variable_to_send_2 = 3 # 10
uart.write(bytes([variable_to_send_2]))
print("已发送数据: variable_to_send_2")
if (variable_to_send_2 == 1):
    variable_to_send_2 = 110
elif (variable_to_send_2 == 2):
    variable_to_send_2 = 220
elif (variable_to_send_2 == 3):
    variable_to_send_2 = 10

# 发送数据 最多可再叠加多少轮N
N = 6
uart.write(bytes([N]))
print("已发送数据: 0")

# 发送数据 相关的阈值L
L = 2
uart.write(bytes([L]))
print("已发送数据: 0")

# 发送数据 是否开启滤波器
uart.write(bytes([0]))
print("已发送数据: 0")

# 初始化数据和参数
samples = 128
# repeat = 30
interval = 1 / 11.1  # 11.1Hz 发送速率
averaged_data = np.zeros((3, samples), dtype=float)
averaged_data_last = np.zeros((3, samples), dtype=float)
# 定义数据长度和范围
data_length = 512
value_range = np.arange(-10, 21)  # 生成-10到20的数组

# 生成循环填充的数据
data_o = np.tile(value_range, (data_length // len(value_range)) + 1)[:data_length]
print("data_o", data_o)
stop_loops = False
for db_level in range(11):
    if stop_loops:
        break
    averaged_data_last = np.zeros((3, samples), dtype=float)
    for corr_time_index in range(N + 1):
        if stop_loops:
            break

        # 发送和叠加平均数据
        for round_idx in range(3):
            if(corr_time_index == 0):
                repeat = variable_to_send_1
            else:
                repeat = variable_to_send_2
            print(f"开始第 {round_idx + 1} 轮发送...")
            for i in range(repeat):
                # 生成数据，从 (i + round_idx * repeat + 1) 开始的递增序列
                # data = np.arange(i + round_idx * repeat + 1, i + round_idx * repeat + samples + 1)
                if(corr_time_index == 0):
                    if(round_idx == 0):
                        start_index = 3
                    elif(round_idx == 1):
                        start_index = 1
                    elif (round_idx == 2):
                        start_index = 0
                else:
                    start_index = 0
                data = data_o[start_index:start_index + 128]
                print("start_index", start_index)

                # 发送 128 个 16bit 数据
                for value in data:
                    value_16bit = value & 0xFFFF
                    uart.write(bytes([value_16bit & 0xFF]))
                    uart.write(bytes([(value_16bit >> 8) & 0xFF]))
                print(f"db_level：{10-db_level}，corr_time_index：{corr_time_index}，第 {round_idx + 1} 轮的第{i}个数据 data")
                # 数据累加
                averaged_data_last[round_idx] += data
                print(f"累加db_level：{10-db_level}，corr_time_index：{corr_time_index}，第 {round_idx + 1} 轮的第{i}个数据 averaged_data_last[round_idx]")
                time.sleep(interval)

            # 平均化数据
            averaged_data[round_idx] = averaged_data_last[round_idx] // (330 + corr_time_index * repeat)
            print(f"db_level：{10-db_level}，corr_time_index：{corr_time_index}，第 {round_idx + 1} 轮的平均后的数据 {averaged_data[round_idx]}")
        # 计算相关性和最大值索引
        corr_0 = np.correlate(averaged_data[0], averaged_data[1], mode='full')
        corr_1 = np.correlate(averaged_data[0], averaged_data[2], mode='full')
        corr_2 = np.correlate(averaged_data[1], averaged_data[2], mode='full')
        max_corr_index_0 = np.argmax(corr_0)
        max_corr_index_1 = np.argmax(corr_1)
        max_corr_index_2 = np.argmax(corr_2)
        index_0 = np.abs(max_corr_index_0 - 127)
        index_1 = np.abs(max_corr_index_1 - 127)
        index_2 = np.abs(max_corr_index_2 - 127)
        print(f"index_0: {index_0}")
        print(f"index_1: {index_1}")
        print(f"index_2: {index_2}")
        # corr_time = corr_time + 1

        # 等待接收数据
        received_data = None

        print("等待接收数据...")
        time.sleep(2)
        byte = uart.read(1)
        if byte:
            received_data = byte[0]
            print(f"接收到数据: {received_data}")
            if(received_data == 100):
                print("请播放下一个声音分贝...")
                break
            elif(received_data != 100):
                # 关闭 UART
                stop_loops = True
                uart.close()
                print("UART 连接已关闭")
                break
        elif received_data is None:
            print("未接收到数据，程序continue。")
            continue

    # 等待接收数据
    received_data = None

    print("等待接收数据...")
    time.sleep(2)
    byte = uart.read(1)
    if byte:
        received_data = byte[0]
        print(f"接收到数据: {received_data}")
        break
    elif received_data is None:
        print("未接收到数据，程序continue。")
        continue

# 关闭 UART
uart.close()
print("UART 连接已关闭")
