import os
import numpy as np
import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import DataLoader, TensorDataset
from sklearn.metrics import accuracy_score
from torchvision import datasets, transforms
import pandas as pd
import matplotlib.pyplot as plt
import torch
import torch.nn.functional as F
from sklearn.model_selection import KFold
from openpyxl import load_workbook
# from torch.quantization import get_default_qat_qconfig
import sys

print("CUDA", torch.cuda.is_available())
# 检查CUDA是否可用，并据此设置device
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")


# Parameters for the synthetic dataset
num_sequences = 1000
sequence_length = 128
num_special_points = 50
fs = 15625
desiredFs = fs / 1000

standard_1 = round(desiredFs * 1.3)
standard_2 = round(desiredFs * 3.5)
standard_3 = round(desiredFs * 5.5)

N0 = round(desiredFs * 0.8)  # 张量的长度
N1 = round(desiredFs * 2 - desiredFs * 0.8)
N2 = round(desiredFs * 2.8 - desiredFs * 2)
N3 = round(desiredFs * 4 - desiredFs * 2.8)
N4 = round(desiredFs * 4.9 - desiredFs * 4)
N5 = round(desiredFs * 6.2 - desiredFs * 4.9)
N6 = round(desiredFs * 8 - desiredFs * 6.2)
zeros_tensor0 = torch.zeros(N0)
zeros_tensor2 = torch.zeros(N2)
zeros_tensor4 = torch.zeros(N4)
zeros_tensor6 = torch.zeros(N6)
ones_tensor1 = torch.ones(N1)
ones_tensor3 = torch.ones(N3)
ones_tensor5 = torch.ones(N5)

# 将它们拼接成一个长度为 2N 的张量
combined_tensor = torch.cat((zeros_tensor0, ones_tensor1, zeros_tensor2, ones_tensor3, \
                             zeros_tensor4, ones_tensor5, zeros_tensor6, torch.zeros(4)),  dim=0).view(1, -1).float()
# 找到所有1的索引
indices_of_ones = torch.where(combined_tensor == 1)[1]

# 找到不连续的索引间隔
diff_indices = torch.where(torch.diff(indices_of_ones) > 1)

index_1 = indices_of_ones[0:diff_indices[0][0] + 1]
index_2 = indices_of_ones[diff_indices[0][0] + 1:diff_indices[0][1] + 1]
index_3 = indices_of_ones[diff_indices[0][1] + 1:]
# print("index_1", index_1)
# print("index_2", index_2)
# print("index_3", index_3)
near_5_5 = round(desiredFs * 5.5)
near_2 = round(desiredFs * 2)
near_2_5 = round(desiredFs * 2.5)
near_4 = round(desiredFs * 4)
near_3_5 = round(desiredFs * 3.5)
near_1_5 = round(desiredFs * 1.5)
# print("near_1_5", near_1_5)
# print("near_2", near_2)
# print("near_2_5", near_2_5)
# print("near_4", near_4)
# print("near_3_5", near_3_5)


def find_next_power_of_two(scale):
    exponent = 0
    while True:
        power_of_two = 2 ** exponent
        if power_of_two > scale:
            return power_of_two
        exponent += 1


# quantize_to_int16
def quantize_to_int16(tensor, min_val, max_val):
    scale = (2**7 - 1) / (max(abs(max_val),  abs(min_val)))
    scale = find_next_power_of_two(scale)
    # print("scale", scale)
    zero_point = 0
    # print("tensor", tensor)
    # 量化
    quantized = np.round(((tensor - zero_point) * scale + zero_point).cpu().detach().numpy()).astype(np.int32)
    # print("quantized", quantized)
    quantized = (quantized - zero_point) / scale + zero_point
    # print("torch.tensor(quantized)", torch.tensor(quantized))
    return torch.tensor(quantized).to(device)


class QuantizeToInt16(torch.autograd.Function):
    @staticmethod
    def forward(ctx, input, scale):
        ctx.save_for_backward(input, scale)
        quantized = torch.round(input * scale).to(torch.int16)
        # quantized = torch.floor(quantized / 2**5)
        dequantized = quantized.to(torch.float32) / scale
        return dequantized

    @staticmethod
    def backward(ctx, grad_output):
        input, scale = ctx.saved_tensors
        grad_input = grad_output.clone()
        return grad_input, None


def quantize_to_int16_2(tensor, min_val, max_val):
    scale = torch.tensor((2**15) / 8, dtype=tensor.dtype, device=tensor.device)
    return QuantizeToInt16.apply(tensor, scale)


class FocalLoss(nn.Module):
    def __init__(self, alpha=None, gamma=2.0):
        super(FocalLoss, self).__init__()
        if alpha is None:
            self.alpha = torch.tensor([0.12, 0.88])  # 为每个类别设定不同的alpha值
        else:
            self.alpha = torch.tensor([alpha, 1 - alpha])
        self.gamma = gamma

    def forward(self, inputs, targets):
        p = torch.sigmoid(inputs)
        pt = targets * p + (1 - targets) * (1 - p)
        alpha_t = targets * self.alpha[1] + (1 - targets) * self.alpha[0]
        log_pt = F.binary_cross_entropy_with_logits(inputs, targets, reduction='none')
        loss = alpha_t * (1 - pt) ** self.gamma * log_pt
        return loss.mean()


criterion = nn.BCEWithLogitsLoss()
# criterion = nn.MSELoss()  # 使用均方误差损失
# criterion = nn.L1Loss()  # 使用均绝对误差损失

def loss_single(output, target):
    # output = torch.floor(output)
    # print("output.shape", output.shape)
    predicted_index_1 = torch.where(output == 1)
    # print("predicted_index_1", predicted_index_1)
    # print("predicted_index_1[0]", predicted_index_1[0])
    # print("len(predicted_index_1[0])", len(predicted_index_1[0]))
    predicted_index_2 = torch.where(output == 2)
    predicted_index_3 = torch.where(output == 4)
    target_index_1 = torch.where(target == 1)
    # print("target_index_1", target_index_1)
    # print("target_index_1[0]", target_index_1[0])
    # print("len(target_index_1[0])", len(target_index_1[0]))
    target_index_2 = torch.where(target == 2)
    target_index_3 = torch.where(target == 4)
    loss_1 = criterion(output[index_1], target[index_1])
    loss_2 = criterion(output[index_2], target[index_2])
    loss_3 = criterion(output[index_3], target[index_3])
    # if (len(predicted_index_1[0]) > 0 and len(target_index_1[0]) > 0):
    #     loss_1 = (predicted_index_1[0].float() - target_index_1[0].float()).abs().sum()
    # elif(len(predicted_index_1[0]) == 0 and len(target_index_1[0]) == 0):
    #     loss_1 = torch.tensor(0.0, requires_grad=True)
    # else:
    #     loss_1 = torch.tensor(6.0, requires_grad=True)
    #
    # if (len(predicted_index_2[0]) > 0 and len(target_index_2[0]) > 0):
    #     loss_2 = (predicted_index_2[0].float() - target_index_2[0].float()).abs().sum()
    # elif(len(predicted_index_2[0]) == 0 and len(target_index_2[0]) == 0):
    #     loss_2 = torch.tensor(0.0, requires_grad=True)
    # else:
    #     loss_2 = torch.tensor(6.0, requires_grad=True)
    #
    # if (len(predicted_index_3[0]) > 0 and len(target_index_3[0]) > 0):
    #     loss_3 = (predicted_index_3[0].float() - target_index_3[0].float()).abs().sum()
    # elif(len(predicted_index_3[0]) == 0 and len(target_index_3[0]) == 0):
    #     loss_3 = torch.tensor(0.0, requires_grad=True)
    # else:
    #     loss_3 = torch.tensor(6.0, requires_grad=True)

    loss = loss_1 + loss_2 + loss_3
    # print("loss_1", loss_1)
    # print("loss_2", loss_2)
    # print("loss_3", loss_3)
    # print("loss", loss)
    return loss


def choose_peak(predicted, data, index):
    # 从predicted中获取特定索引的值，并找到值为1的索引
    predicted_index_1 = torch.where(predicted[index] == 1)[0]

    # 找到不连续的索引间隔
    diff_indices_1 = torch.where(torch.diff(index[predicted_index_1]) > 1)[0]
    # 结果列表，用于保存每个段的最大值索引
    max_indices_1 = []
    # 判断diff_indices是否为空
    if len(diff_indices_1) == 0:
        # 如果没有不连续的索引间隔，直接返回index[predicted_index_1]
        continuous_segments_1 = index[predicted_index_1]
        if continuous_segments_1.nelement() == 0:
            # 如果continuous_segments_1是空的
            max_indices_1 = torch.tensor([])  # 返回一个空的张量
        else:
            # 如果不为空，计算平均值并向下取整
            max_indices_1_f = torch.floor(torch.mean(continuous_segments_1.float()))
            # print("max_indices_1_f", max_indices_1_f)
            max_indices_1 = torch.tensor([max_indices_1_f.item()], dtype=torch.int32)
            # print("max_indices_1", max_indices_1)
    else:
        # 如果有不连续的索引间隔，将索引段分开并返回每个连续段
        continuous_segments_1 = []
        start = 0
        for diff_index in diff_indices_1:
            end = diff_index.item() + 1
            continuous_segments_1.append(index[predicted_index_1[start:end]])
            start = end
        continuous_segments_1.append(index[predicted_index_1[start:]])

        # 遍历连续段
        for segment in continuous_segments_1:
            if len(segment) == 1:
                # 如果段只有一个元素，直接添加
                max_indices_1.append(segment.item())
            else:
                # 如果段有多个元素，找到其中的最大值索引
                mean_index = torch.floor(torch.mean(segment.float()))
                max_indices_1.append(mean_index.item())
    # print("max_indices_1", max_indices_1)
    return torch.tensor(max_indices_1, dtype=torch.int32)


def find_nearest(array, value):
    # print("array", array)
    # print("value", value)
    """Helper function to find the index of the nearest element in an array to a given value."""
    array = torch.tensor(array)
    idx = (torch.abs(array - value)).argmin()
    return idx, array[idx:idx+1]


def process_peaks(peak_1, peak_2, peak_3, desiredFs):
    # Define thresholds based on desiredFs
    near_1_5 = round(desiredFs * 1.5)
    near_3_5 = round(desiredFs * 3.5)
    near_5_5 = round(desiredFs * 5.5)
    final_peak3 = torch.tensor([])
    final_peak2 = torch.tensor([])
    final_peak1 = torch.tensor([])

    # Process peak_3
    if peak_3.numel() > 0:
        if peak_3.numel() == 1:
            final_peak3 = peak_3
        else:
            _, final_peak3_all = find_nearest(peak_3, near_5_5)
            if final_peak3_all.numel() > 1:
                final_peak3 = final_peak3_all[0]
            else:
                final_peak3 = final_peak3_all  # or any default value if necessary


    # Process peak_3
    if peak_2.numel() > 0:
        if peak_2.numel() == 1:
            final_peak2 = peak_2
        else:
            _, final_peak2_all = find_nearest(peak_2, near_3_5)
            if final_peak2_all.numel() > 1:
                final_peak2 = final_peak2_all[0]
            else:
                final_peak2 = final_peak2_all  # or any default value if necessary

    # Process peak_3
    if peak_1.numel() > 0:
        if peak_1.numel() == 1:
            final_peak1 = peak_1
        else:
            _, final_peak1_all = find_nearest(peak_1, near_1_5)
            if final_peak1_all.numel() > 1:
                final_peak1 = final_peak1_all[0]
            else:
                final_peak1 = final_peak1_all  # or any default value if necessary
    return final_peak1, final_peak2, final_peak3


def check_accuracy(predicted, truelabel, data):
    peak_1 = choose_peak(predicted, data, index_1)
    peak_2 = choose_peak(predicted, data, index_2)
    peak_3 = choose_peak(predicted, data, index_3)
    final_peak1, final_peak2, final_peak3 = process_peaks(peak_1, peak_2, peak_3, desiredFs)
    truelabel_index_1 = torch.where(truelabel[index_1] == 1)[0]
    truelabel_index_2 = torch.where(truelabel[index_2] == 1)[0]
    truelabel_index_3 = torch.where(truelabel[index_3] == 1)[0]
    # 计算索引的平均值，并取floor；如果没有1，则使用index的一半
    if len(final_peak1) > 0 and len(index_1[truelabel_index_1]) > 0:
        # 获取索引的值并扩展
        selected_indices = index_1[truelabel_index_1]
        expanded_indices_1 = [selected_indices.min().item() - 1, selected_indices.max().item() + 1]
        expanded_indices_1 = torch.tensor(expanded_indices_1 + selected_indices.tolist())
        is_true = torch.isin(final_peak1, expanded_indices_1)
        if is_true.any():
            judge_1 = 1
        else:
            judge_1 = 0
    elif len(final_peak1) == 0 and len(index_1[truelabel_index_1]) == 0:
        judge_1 = 1
    elif len(final_peak1) > 0 and len(index_1[truelabel_index_1]) == 0:
        judge_1 = 0  # 没有1时使用index的一半
    elif len(final_peak1) == 0 and len(index_1[truelabel_index_1]) > 0:
        judge_1 = 0  # 没有1时使用index的一半

    # 计算索引的平均值，并取floor；如果没有1，则使用index的一半
    if len(final_peak2) > 0 and len(index_2[truelabel_index_2]) > 0:
        # 获取索引的值并扩展
        selected_indices = index_2[truelabel_index_2]
        expanded_indices_2 = [selected_indices.min().item() - 1, selected_indices.max().item() + 1]
        expanded_indices_2 = torch.tensor(expanded_indices_2 + selected_indices.tolist())
        is_true = torch.isin(final_peak2, expanded_indices_2)
        # is_true = torch.isin(final_peak2, index_2[truelabel_index_2])
        if is_true.any():
            judge_2 = 1
        else:
            judge_2 = 0
    elif len(final_peak2) == 0 and len(index_2[truelabel_index_2]) == 0:
        judge_2 = 1
    elif len(final_peak2) > 0 and len(index_2[truelabel_index_2]) == 0:
        judge_2 = 0  # 没有1时使用index的一半
    elif len(final_peak2) == 0 and len(index_2[truelabel_index_2]) > 0:
        judge_2 = 0  # 没有1时使用index的一半

    # 计算索引的平均值，并取floor；如果没有1，则使用index的一半
    if len(final_peak3) > 0 and len(index_3[truelabel_index_3]) > 0:
        # 获取索引的值并扩展
        selected_indices = index_3[truelabel_index_3]
        expanded_indices_3 = [selected_indices.min().item() - 1, selected_indices.max().item() + 1]
        expanded_indices_3 = torch.tensor(expanded_indices_3 + selected_indices.tolist())
        is_true = torch.isin(final_peak3, expanded_indices_3)
        # is_true = torch.isin(final_peak3, index_3[truelabel_index_3])
        if is_true.any():
            judge_3 = 1
        else:
            judge_3 = 0
    elif len(final_peak3) == 0 and len(index_3[truelabel_index_3]) == 0:
        judge_3 = 1
    elif len(final_peak3) > 0 and len(index_3[truelabel_index_3]) == 0:
        judge_3 = 0  # 没有1时使用index的一半
    elif len(final_peak3) == 0 and len(index_3[truelabel_index_3]) > 0:
        judge_3 = 0  # 没有1时使用index的一半
    # print("judge_1", judge_1)
    # print("judge_2", judge_2)
    # print("judge_3", judge_3)
    return judge_1, judge_2, judge_3


combined_tensor = combined_tensor.to(device)
train_path = "D:\\learn\\filter\\ABR\\abr\\python\\newtrain"
label_path = "D:\\learn\\filter\\ABR\\abr\\python\\motify"


train_data = []
label_data = []


for file in os.listdir(train_path):
    if file.endswith('.csv'):
        data = pd.read_csv(os.path.join(train_path, file), header=None)
        train_data.append(np.reshape(data.iloc[:, 1].values.transpose(), (1, 128)))
print("训练数据", np.array(train_data).shape)


for file in os.listdir(label_path):
    if file.endswith('.csv'):
        data = pd.read_csv(os.path.join(label_path, file), header=None)
        label_data.append(np.reshape(data.iloc[:, 0].values.transpose(), (1, 128)))
print("训练标签数据", np.array(label_data).shape)

# 确保数据和标签数量相同
assert len(train_data) == len(label_data), "数据和标签数量不匹配"


train_tensor = torch.tensor(train_data)
label_tensor = torch.tensor(label_data)

kf = KFold(n_splits=5, shuffle=True, random_state=0)
# 用于存储每次交叉验证的准确率
accuracies = []
proportions_of_eval_1 = []
proportions_of_eval_2 = []
proportions_of_eval_3 = []
for fold, (train_idx, val_idx) in enumerate(kf.split(train_tensor)):
    # 创建训练和验证集的子集
    train_data_fold = train_tensor[train_idx]
    train_label_fold = label_tensor[train_idx]
    val_data_fold = train_tensor[val_idx]
    val_label_fold = label_tensor[val_idx]

    # 创建 TensorDataset
    train_dataset_fold = TensorDataset(train_data_fold, train_label_fold)
    val_dataset_fold = TensorDataset(val_data_fold, val_label_fold)

    # 创建 DataLoader
    train_loader_fold = DataLoader(train_dataset_fold, batch_size=1, shuffle=True)
    val_loader_fold = DataLoader(val_dataset_fold, batch_size=1, shuffle=False)



    class CustomUpsample(nn.Module):
        def __init__(self, in_channels, out_channels):
            super(CustomUpsample, self).__init__()
            self.upsample = nn.Upsample(scale_factor=2, mode='nearest')
            self.conv = nn.Conv1d(in_channels, out_channels, kernel_size=1, bias=False)

        def forward(self, x):
            x = self.upsample(x)
            x = self.conv(x)
            return x


    output_ranges = {}
    class UNet(nn.Module):
        def __init__(self, in_channels, out_channels):
            super(UNet, self).__init__()
            # self.out_channels = 1
            # self.in_channels = 1
            # 编码器（收缩路径）
            # self.bn1 = nn.BatchNorm1d(16)
            # self.bn2 = nn.BatchNorm1d(32)
            # self.bn3 = nn.BatchNorm1d(64)
            self.enc_conv1 = nn.Conv1d(in_channels, 8, kernel_size=5, padding=2, bias=False)
            self.enc_conv2 = nn.Conv1d(8, 16, kernel_size=5, padding=2, bias=False)
            self.enc_conv3 = nn.Conv1d(16, 32, kernel_size=5, padding=2, bias=False)
            self.pool = nn.MaxPool1d(2)
            self.relu1 = nn.ReLU()
            # 解码器（扩张路径）
            # self.upconv1 = nn.ConvTranspose1d(32, 16, kernel_size=4, stride=2, padding=1)
            # self.upconv2 = nn.ConvTranspose1d(64, 32, kernel_size=4, stride=2, padding=1)
            self.upconv1 = CustomUpsample(16, 8)
            self.upconv2 = CustomUpsample(32, 16)
            # dilation=2
            self.dec_conv0 = nn.Conv1d(32, 32, kernel_size=5, padding=4, dilation=2, bias=False)
            self.dec_conv1 = nn.Conv1d(32, 16, kernel_size=5, padding=4, dilation=2, bias=False)
            self.dec_conv2 = nn.Conv1d(16, 8, kernel_size=5, padding=4, dilation=2, bias=False)
            self.dec_conv3 = nn.Conv1d(8, out_channels, kernel_size=5, padding=4, dilation=2, bias=False)
            # self.dequant = torch.ao.quantization.DeQuantStub()


        def forward(self, x):
            x = x.to(torch.float32)
            # 编码器
            # x = self.quant(x)
            enc1 = self.relu1(self.enc_conv1(x))
            self._update_output_range('enc1', enc1)
            enc1 = quantize_to_int16_2(enc1, enc1.min(), enc1.max())  # 量化第一个全连接层的输出
            # enc1 = quantize_to_int20(enc1)
            enc2 = self.relu1(self.enc_conv2(self.pool(enc1)))
            self._update_output_range('enc2', enc2)
            enc2 = quantize_to_int16_2(enc2, enc2.min(), enc2.max())  # 量化第一个全连接层的输出
            # enc2 = quantize_to_int20(enc2)
            enc3 = self.relu1(self.enc_conv3(self.pool(enc2)))
            self._update_output_range('enc3', enc3)
            enc3 = quantize_to_int16_2(enc3, enc3.min(), enc3.max())  # 量化第一个全连接层的输出
            # enc3 = quantize_to_int20(enc3)

            # 解码器
            dec0 = self.relu1(self.dec_conv0(enc3))
            self._update_output_range('dec0', dec0)
            dec0 = quantize_to_int16_2(dec0, dec0.min(), dec0.max())  # 量化第一个全连接层的输出
            dec0_up = self.upconv2(dec0)
            self._update_output_range('dec0_up', dec0_up)
            dec0_up = quantize_to_int16_2(dec0_up, dec0_up.min(), dec0_up.max())  # 量化第一个全连接层的输出
            dec1 = self.relu1(self.dec_conv1(torch.cat([enc2, dec0_up], dim=1)))
            self._update_output_range('dec1', dec1)
            dec1 = quantize_to_int16_2(dec1, dec1.min(), dec1.max())  # 量化第一个全连接层的输出
            dec1_up = self.upconv1(dec1)
            self._update_output_range('dec1_up', dec1_up)
            dec1_up = quantize_to_int16_2(dec1_up, dec0_up.min(), dec0_up.max())  # 量化第一个全连接层的输出
            dec2 = self.relu1(self.dec_conv2(torch.cat([enc1, dec1_up], dim=1)))
            self._update_output_range('dec2', dec2)
            dec2 = quantize_to_int16_2(dec2, dec2.min(), dec2.max())  # 量化第一个全连接层的输出
            dec3 = self.dec_conv3(dec2)
            self._update_output_range('dec3', dec3)
            dec3 = dec3.view(dec3.size(0), -1)
            dec3 = dec3 * combined_tensor
            return dec3

        def _update_output_range(self, layer_name, tensor):
            min_val = tensor.min().item()
            max_val = tensor.max().item()
            if layer_name not in output_ranges:
                output_ranges[layer_name] = {'min': min_val, 'max': max_val}
            else:
                if min_val < output_ranges[layer_name]['min']:
                    output_ranges[layer_name]['min'] = min_val
                if max_val > output_ranges[layer_name]['max']:
                    output_ranges[layer_name]['max'] = max_val


    # Create the model, loss function, and optimizer
    model = UNet(in_channels=1, out_channels=1).float().to(device)
#     model = model.float()  # 将模型转换为 FloatTensor
#     criterion = nn.BCEWithLogitsLoss()
    optimizer = optim.Adam(model.parameters(), lr=0.001, weight_decay=1e-4)

    # Training loop
    num_epochs = 100
    running_loss = 0.0
    correct = 0
    total = 0
    # losses = []
    # # 创建一个图形
    # plt.figure()
    # plt.clf()
    for epoch in range(num_epochs):
        # total_loss = 0  # 每个epoch开始时重置总损失
        predicteds_train = []
        target_train = []
        accuracy_train_list_1 = []
        accuracy_train_list_2 = []
        accuracy_train_list_3 = []

        for batch_idx, (data, target) in enumerate(train_loader_fold):
            # print("batch_idx", batch_idx)
            # 将数据和标签发送到设备
            data, target = data.to(device), target.to(device)
            data = torch.floor(data * (2**15 - 1)) / (2**15 - 1)
            # print("target.shape", target.shape)
            optimizer.zero_grad()
            output = model(data)
            target = target.reshape(target.size(0), target.size(2))
            target = target.to(torch.float32)

            # 创建Focal Loss实例
            focal_loss = FocalLoss(gamma=1.0, alpha=0.25)
            # focal_loss = FocalLoss()
            # print("output", output)
            loss = focal_loss(output, target)  # 这将计算损失
            # loss = FocalLoss(output, target)
            loss.backward()
            # # 打印每一层的梯度
            # print("Gradients:")
            # for name, param in model.named_parameters():
            #     if param.grad is not None:
            #         print(f"{name}.grad:\n{param.grad}")
            #     else:
            #         print(f"{name}.grad is None")
            optimizer.step()

            # 累加损失
            running_loss = (loss.item() + running_loss) / 2

            # 计算准确率
            predicted = torch.sigmoid(output).round()
            predicteds_train.extend(predicted.detach())
            target_train.extend(target.detach())
            # print("predicted", predicted.shape[0])
            for i in range(predicted.shape[0]):
                # print("data[i]", data[i][0].shape)
                # print("predicted[i]", predicted[i].shape)
                wave_1 = check_accuracy(predicted[i], target[i], data[i][0])
                # wave_2 = check_accuracy(predicted[i], target[i], index_2, 2)
                # wave_3 = check_accuracy(predicted[i], target[i], index_3, 4)
                accuracy_train_list_1.append(wave_1[0])
                accuracy_train_list_2.append(wave_1[1])
                accuracy_train_list_3.append(wave_1[2])

        # 计算每轮的平均损失和准确率
        predicteds_train = torch.cat(predicteds_train, dim=0).cpu().numpy().flatten()
        target_train = torch.cat(target_train, dim=0).cpu().numpy().flatten()
        epoch_loss = running_loss / len(train_loader_fold)
        accuracy_train = 100 * accuracy_score(target_train, predicteds_train)
        print(f"Epoch {epoch+1}/{num_epochs}, Loss: {epoch_loss:.4f}, Accuracy: {accuracy_train:.2f}%")
        # 计算1的数量
        count_ones_1 = accuracy_train_list_1.count(1)
        # 计算列表总长度
        total_items_1 = len(accuracy_train_list_1)
        # 计算1的比例
        proportion_of_ones_1 = count_ones_1 / total_items_1
        # 转换为百分比
        percentage_of_ones_1 = proportion_of_ones_1 * 100
        # 计算1的数量
        count_ones_2 = accuracy_train_list_2.count(1)
        # 计算列表总长度
        total_items_2 = len(accuracy_train_list_2)
        # 计算1的比例
        proportion_of_ones_2 = count_ones_2 / total_items_2
        # 转换为百分比
        percentage_of_ones_2 = proportion_of_ones_2 * 100
        # 计算1的数量
        count_ones_3 = accuracy_train_list_3.count(1)
        # 计算列表总长度
        total_items_3 = len(accuracy_train_list_3)
        # 计算1的比例
        proportion_of_ones_3 = count_ones_3 / total_items_3
        # 转换为百分比
        percentage_of_ones_3 = proportion_of_ones_3 * 100
        print(f"Accuracy1: {percentage_of_ones_1:.2f}%, Accuracy2: {percentage_of_ones_2:.2f}%, Accuracy3: {percentage_of_ones_3:.2f}%")

        # save the parameter of the model
        torch.save(model.state_dict(), 'model_epoch_test.pth')

        # 遍历 state_dict 并打印每个参数
        loaded_state_dict = torch.load('model_epoch_test.pth')
        # 读取网络中的所有权重
        all_weights = []
        for param_tensor in loaded_state_dict:
            # print(param_tensor, "\t", loaded_state_dict[param_tensor].size())
            tensor = loaded_state_dict[param_tensor]
            all_weights.append(tensor.flatten())

        # 将所有权重拼接在一起计算整体的 min 和 max 值
        all_weights_tensor = torch.cat(all_weights)
        min_val, max_val = all_weights_tensor.min(), all_weights_tensor.max()

        # 量化每个权重
        for param_tensor in loaded_state_dict:
            tensor = loaded_state_dict[param_tensor]
            quantized_tensor = quantize_to_int16(tensor, min_val, max_val)
            loaded_state_dict[param_tensor] = quantized_tensor
        #     # 检查 tensor 是否为权重（而不是偏置），且维度大于1
        #     if "weight" in param_tensor:
        #         # 提取通道数
        #         channels = tensor.size(0)
        #
        #         # 遍历每个通道并打印其数据
        #         for i in range(channels):
        #             # print(f"通道 {i} 的数据:", tensor[i].cpu().numpy())
        #             # print(tensor[i].cpu().numpy())  # 假设 tensor 是 2D 或更高维度的
        #             tensor[i] = quantize_to_int16(tensor[i])
        # #                     print(f"通道 {i} repair的数据:", tensor[i].cpu().numpy())
        torch.save(loaded_state_dict, 'model_epoch_test.pth')
        #         if (epoch > 0):
        print('--------------------------------------------------------------------------------')
        model.load_state_dict(torch.load('model_epoch_test.pth'))
    #         print('model_epoch_test_data',loaded_state_dict[param_tensor])
    print("output_ranges", output_ranges)
    test_loader = val_loader_fold

    # Evaluate the model on test data
    model.eval()
    predictions = []
    true_labels = []
    datatest = []
    accuracy_eval_list_1 = []
    accuracy_eval_list_2 = []
    accuracy_eval_list_3 = []
    with torch.no_grad():
        for data, target in test_loader:
            data, target = data.to(device), target.to(device)
            data = torch.floor(data * (2**15 - 1)) / (2**15 - 1)
            output = model(data)
            predicted = torch.sigmoid(output).round()
            predictions.extend(predicted)
            true_labels.extend(target)
            datatest.extend(data)
            for j in range(predicted.shape[0]):
                print("j", j)
                # print("predicted.shape[0]", predicted[j].shape)
                # print("target.shape[0]", target[j][0].shape)
                # print("target.shape[0]", data[j][0].shape)
                wave_eval_1 = check_accuracy(predicted[j], target[j][0], data[j][0])
                # wave_2 = check_accuracy(predicted[i], target[i], index_2, 2)
                # wave_3 = check_accuracy(predicted[i], target[i], index_3, 4)
                accuracy_eval_list_1.append(wave_eval_1[0])
                accuracy_eval_list_2.append(wave_eval_1[1])
                accuracy_eval_list_3.append(wave_eval_1[2])
                # wave_eval_1 = check_accuracy(predicted[j], target[j][0], index_1, 1)
                # wave_eval_2 = check_accuracy(predicted[j], target[j][0], index_2, 2)
                # wave_eval_3 = check_accuracy(predicted[j], target[j][0], index_3, 4)
                # accuracy_eval_list_1.append(wave_eval_1)
                # accuracy_eval_list_2.append(wave_eval_2)
                # accuracy_eval_list_3.append(wave_eval_3)

    # 计算准确率并添加到列表中
    predictions = torch.cat(predictions, dim=0).cpu().numpy().flatten()
    true_labels = torch.cat(true_labels, dim=0).cpu().numpy().flatten()
    datatest = torch.cat(datatest, dim=0).cpu().numpy().flatten()
    accuracy = accuracy_score(true_labels, predictions)
    # 计算1的数量
    count_eval_1 = accuracy_eval_list_1.count(1)
    # 计算列表总长度
    total_eval_1 = len(accuracy_eval_list_1)
    # 计算1的比例
    proportion_of_eval_1 = count_eval_1 / total_eval_1

    # 计算1的数量
    count_eval_2 = accuracy_eval_list_2.count(1)
    # 计算列表总长度
    total_eval_2 = len(accuracy_eval_list_2)
    # 计算1的比例
    proportion_of_eval_2 = count_eval_2 / total_eval_2

    # 计算1的数量
    count_eval_3 = accuracy_eval_list_3.count(1)
    # 计算列表总长度
    total_eval_3 = len(accuracy_eval_list_3)
    # 计算1的比例
    proportion_of_eval_3 = count_eval_3 / total_eval_3

    proportions_of_eval_1.append(proportion_of_eval_1)
    proportions_of_eval_2.append(proportion_of_eval_2)
    proportions_of_eval_3.append(proportion_of_eval_3)
    accuracies.append(accuracy)
    print(f"Accuracy: {accuracy:.4f}")
    print(f"proportion_of_eval_1: {proportion_of_eval_1:.4f}")
    print(f"proportion_of_eval_2: {proportion_of_eval_2:.4f}")
    print(f"proportion_of_eval_3: {proportion_of_eval_3:.4f}")


    # # 保存模型
    # filename = f'data16bitweight8bitconv16bit8maxallconvmodel_eval1_{proportion_of_eval_1:.4f}_eval2_{proportion_of_eval_2:.4f}_eval3_{proportion_of_eval_3:.4f}.pth'
    # torch.save(model.state_dict(), filename)

    predictions = np.asarray(predictions)
    true_labels = np.asarray(true_labels)
    datatest = np.asarray(datatest)
    predictions = predictions.reshape(-1, 128)
    true_labels = true_labels.reshape(-1, 128)
    datatest = datatest.reshape(-1, 128)
    print(np.array(datatest).shape)
    # sys.exit()
# 计算平均准确率
average_proportions_of_eval_1 = np.mean(proportions_of_eval_1)
average_proportions_of_eval_2 = np.mean(proportions_of_eval_2)
average_proportions_of_eval_3 = np.mean(proportions_of_eval_3)
average_accuracy = np.mean(accuracies)
# 输出平均准确率
print("平均准确率:", f"Accuracy: {average_accuracy:.4f}")
print("平均准确率:", f"average_proportions_of_eval_1: {average_proportions_of_eval_1:.4f}")
print("平均准确率:", f"average_proportions_of_eval_2: {average_proportions_of_eval_2:.4f}")
print("平均准确率:", f"average_proportions_of_eval_3: {average_proportions_of_eval_3:.4f}")
# 遍历数组，绘制每一行的折线图
for i in range(datatest.shape[0]):
    fig = plt.figure(i)
    # print("predicted[i].shape", predictions[i].shape)
    # index_1_np = index_1.numpy()
    # index_2_np = index_2.numpy()
    # index_3_np = index_3.numpy()
    plt.plot(np.arange(len(datatest[i]))/desiredFs, datatest[i], color='blue', linewidth=14, label='Data Test')
    # plt.plot(int(np.mean(true_labels[i]))/desiredFs, datatest[i][int(np.mean(true_labels[i]))], 'ro', markersize=10, markerfacecolor='g')
    # plt.plot(np.arange(len(datatest[i]))/desiredFs, true_labels[i], color='orange', linewidth=2, label='True Labels')
    # plt.plot(np.arange(len(datatest[i])) / desiredFs, predictions[i], color='green', linewidth=2, label='Predictions')

    peak_1 = choose_peak(torch.from_numpy(predictions[i]), torch.from_numpy(datatest[i]), index_1)
    peak_2 = choose_peak(torch.from_numpy(predictions[i]), torch.from_numpy(datatest[i]), index_2)
    peak_3 = choose_peak(torch.from_numpy(predictions[i]), torch.from_numpy(datatest[i]), index_3)
    final_peak1, final_peak2, final_peak3 = process_peaks(peak_1, peak_2, peak_3, desiredFs)
    print("true_labels[i]", true_labels[i])
    label_peak_1 = choose_peak(torch.from_numpy(true_labels[i]), torch.from_numpy(datatest[i]), index_1)
    label_peak_2 = choose_peak(torch.from_numpy(true_labels[i]), torch.from_numpy(datatest[i]), index_2)
    label_peak_3 = choose_peak(torch.from_numpy(true_labels[i]), torch.from_numpy(datatest[i]), index_3)
    label_final_peak1, label_final_peak2, label_final_peak3 = process_peaks(label_peak_1, label_peak_2, label_peak_3, desiredFs)
    label_final_peak1_value = int(label_final_peak1.item())
    label_final_peak2_value = int(label_final_peak2.item())
    label_final_peak3_value = int(label_final_peak3.item())
    # print("label_peak_1", label_peak_1)
    # print("label_peak_2", label_peak_2)
    # print("label_peak_3", label_peak_3)
    # print("label_final_peak1_value", label_final_peak1_value)
    # print("label_final_peak2_value", label_final_peak2_value)
    # print("label_final_peak3_value", label_final_peak3_value)
    # 突出显示特定点
    if len(final_peak1) > 0:
        plt.plot(int(np.floor(final_peak1))/desiredFs, datatest[i][int(np.floor(final_peak1))], 'o',  markersize=30, markerfacecolor='g', label=f'Highlighted Point: {datatest[i][int(np.floor(final_peak1))]}')  # 'ro'表示红色圆点
    if len(final_peak2) > 0:
        plt.plot(int(np.floor(final_peak2))/desiredFs, datatest[i][int(np.floor(final_peak2))], 'o',  markersize=30, markerfacecolor='g',  label=f'Highlighted Point: {datatest[i][int(np.floor(final_peak2 ))]}')  # 'ro'表示红色圆点
    if len(final_peak3) > 0:
        plt.plot(int(np.floor(final_peak3))/desiredFs, datatest[i][int(np.floor(final_peak3))], 'o',  markersize=30, markerfacecolor='g', label=f'Highlighted Point: {datatest[i][int(np.floor(final_peak3))]}')  # 'ro'表示红色圆点
# 突出显示特定点
#     if len(label_final_peak1_value) > 0:
#     print("int(label_final_peak1_value/desiredFs)", int(label_final_peak1_value/desiredFs))
#     print("datatest[i][label_final_peak1_value]", datatest[i][label_final_peak1_value])
    plt.plot(int(label_final_peak1_value)/desiredFs, datatest[i][label_final_peak1_value], 'o',  markersize=30, markerfacecolor='r')  # 'ro'表示红色圆点
    # if len(label_final_peak2_value) > 0:
    plt.plot(int(label_final_peak2_value)/desiredFs, datatest[i][label_final_peak2_value], 'o',  markersize=30, markerfacecolor='r')  # 'ro'表示红色圆点
    # if len(label_final_peak3_value) > 0:
    plt.plot(int(label_final_peak3_value)/desiredFs, datatest[i][label_final_peak3_value], 'o',  markersize=30, markerfacecolor='r')  # 'ro'表示红色圆点
# 显示图像
# 显示图像
plt.show()

