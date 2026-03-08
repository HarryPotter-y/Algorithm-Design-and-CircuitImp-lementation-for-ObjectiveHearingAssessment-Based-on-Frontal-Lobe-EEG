import numpy as np
from scipy.signal import lfilter
import csv

# 读取 .coe 文件
def read_coe_file(file_name):
    with open(file_name, 'r') as file:
        lines = file.readlines()

        # 初始化数据数组
        data = []
        is_vector = False
        vector_str = ""

        for line in lines:
            line = line.strip()

            if line.startswith('MEMORY_INITIALIZATION_VECTOR='):
                is_vector = True
                vector_str += line.split('=')[1].strip().rstrip(';')
            elif is_vector and not line.startswith(';'):
                vector_str += line.rstrip(';')

        # 分割字符串并转换为浮点数
        data = [float(x) for x in vector_str.split(',') if x.strip() != '']

    return np.array(data)


# 应用滤波器
def apply_filter(filter_params, data):
    b = filter_params  # 分子系数
    a = [1.0]  # 分母系数为1（FIR滤波器）
    filtered_data = lfilter(b, a, data)

    # 计算群延时
    group_delay = (len(filter_params) - 1) // 2
    filtered_data = filtered_data[group_delay:]
    # 计算补充部分，直到数据长度与原始输入一致
    extra_len = len(data) - len(filtered_data)
    if extra_len > 0:
        # 将原始数据的末尾数据与滤波器的系数继续卷积
        extended_data = np.flip(data[-(len(filter_params) - 1):])

        print("extended_data", extended_data)
        extended_filtered = lfilter(b, a, extended_data)
        print("extended_filtered", extended_filtered)
        filtered_data = np.concatenate([filtered_data, np.flip(extended_filtered[-group_delay:])])

    # 移除群延时影响
    filtered_data = np.floor(filtered_data / 2**10)
    # print("filtered_data", filtered_data)
    return filtered_data


# 读取 CSV 文件的第一列
def read_csv_first_column(csv_file):
    first_column = []
    with open(csv_file, 'r') as file:
        reader = csv.reader(file)
        for row in reader:
            if row:  # 跳过空行
                first_column.append(float(row[0]))
    return np.array(first_column)


# 主程序
filter_params_file = "D:\\learn\\毕业所有文件\\verilog参数文件\\fir_abr_pre.coe"
data_file = "D:\\learn\\毕业所有文件\\verilog参数文件\\rom_488_test.coe"
csv_file = "C:\\Users\\youfei\\Desktop\\output_data.csv"

n = 128
filter_params = read_coe_file(filter_params_file)
data = read_coe_file(data_file)

# print("filter_params", filter_params)
newdata = (3 * data[0:n + 0] + data[3:n + 3]) / 4
print("newdata", newdata)
newdata = np.where(newdata > 0, np.floor(newdata), np.round(newdata))
print("newdata", newdata)
filtered_data_1 = apply_filter(filter_params, newdata)
filtered_data_2 = apply_filter(filter_params, data[0:n + 0])
filtered_data_3 = apply_filter(filter_params, data[2:n + 2])
# 打印滤波后的数据
print("filtered_data_1", filtered_data_1)
print("filtered_data_2", filtered_data_2)
print("filtered_data_3", filtered_data_3)

# 完整互相关
corr_full_1 = np.correlate(filtered_data_1, filtered_data_2, mode='full')
corr_full_2 = np.correlate(filtered_data_1, filtered_data_3, mode='full')
corr_full_3 = np.correlate(filtered_data_2, filtered_data_3, mode='full')
print("corr_full_1:", corr_full_1)
print("corr_full_2:", corr_full_2)
print("corr_full_3:", corr_full_3)
# 找到最大值及其索引
max_value_1 = np.max(corr_full_1)  # 最大值
max_index_1 = np.argmax(corr_full_1)  # 最大值索引

print("Maximum value 1:", max_value_1)
print("Index of maximum value 1:", np.abs(max_index_1 - 127))

max_value_2 = np.max(corr_full_2)  # 最大值
max_index_2 = np.argmax(corr_full_2)  # 最大值索引

print("Maximum value 2:", max_value_2)
print("Index of maximum value 2:", np.abs(max_index_2 - 127))

max_value_3 = np.max(corr_full_3)  # 最大值
max_index_3 = np.argmax(corr_full_3)  # 最大值索引

print("Maximum value 3:", max_value_3)
print("Index of maximum value 3:", np.abs(max_index_3 - 127))
# # 读取 CSV 的第一列
# csv_data = read_csv_first_column(csv_file)
# print("Shape of filtered_data:", filtered_data.shape)
# print("Shape of csv_data:", csv_data.shape)
# # 确保类型一致
# csv_data = csv_data.astype(np.float64)
# # 对比数据
# print("Comparing filtered data with CSV data:")
# differences = np.where(filtered_data != csv_data)  # 找到不相等的索引
# if len(differences) > 0:
#     print(f"Differences found at indices: {differences}")
# else:
#     print("All data points match!")

# print("test", np.floor(-111/1024))
