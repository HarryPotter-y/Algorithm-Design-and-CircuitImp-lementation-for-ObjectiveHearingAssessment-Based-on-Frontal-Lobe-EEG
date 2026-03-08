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


# quantize_to_int16
def quantize_to_int16(tensor, min_val, max_val):
        #     scale = (32767 - (-32768)) / (max_val - min_val)
    scale = (2**7 - 1) / (max(abs(max_val),  abs(min_val)))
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
        quantized = torch.floor(input * scale).to(torch.int16)
        # quantized = torch.floor(quantized / 2**5)
        dequantized = quantized.to(torch.float32) / scale
        return dequantized

    @staticmethod
    def backward(ctx, grad_output):
        input, scale = ctx.saved_tensors
        grad_input = grad_output.clone()
        return grad_input, None


def quantize_to_int16_2(tensor, min_val, max_val):
    scale = torch.tensor((2**15 - 1) / 16, dtype=tensor.dtype, device=tensor.device)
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
        # print("---------------------")
        # print("inputs", inputs)
        # print("inputs.shape", inputs.shape)
        # print("targets", targets)
        # print("targets.shape", targets.shape)
        p = torch.sigmoid(inputs)
        # print("p", p)
        # print("p.shape", p.shape)
        pt = targets * p + (1 - targets) * (1 - p)
        # print("pt", pt)
        # print("pt.shape", pt.shape)
        alpha_t = targets * self.alpha[1] + (1 - targets) * self.alpha[0]
        # print("alpha_t", alpha_t)
        # print("alpha_t.shape", alpha_t.shape)
        log_pt = F.binary_cross_entropy_with_logits(inputs, targets, reduction='none')
        # print("log_pt", log_pt)
        # print("log_pt.shape", log_pt.shape)
        loss = alpha_t * (1 - pt) ** self.gamma * log_pt
        # print("loss", loss)
        # print("loss.shape", loss.shape)
        # print("loss.mean()", loss.mean())
        return loss.mean()


criterion = nn.BCEWithLogitsLoss()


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
    print("final_peak1", final_peak1)
    print("final_peak2", final_peak2)
    print("final_peak3", final_peak3)
    return final_peak1, final_peak2, final_peak3


def check_accuracy(predicted, truelabel, data):
    peak_1 = choose_peak(predicted, data, index_1)
    peak_2 = choose_peak(predicted, data, index_2)
    peak_3 = choose_peak(predicted, data, index_3)
    final_peak1, final_peak2, final_peak3 = process_peaks(peak_1, peak_2, peak_3, desiredFs)
    truelabel_index_1 = torch.where(truelabel[index_1] == 1)[0]
    truelabel_index_2 = torch.where(truelabel[index_2] == 1)[0]
    truelabel_index_3 = torch.where(truelabel[index_3] == 1)[0]
    # print("predicted", predicted)
    # print("final_peak1", peak_1)
    # print("final_peak2", peak_2)
    # print("final_peak3", peak_3)
    # print("final_peak1", final_peak1)
    # print("final_peak2", final_peak2)
    # print("final_peak3", final_peak3)
    # print("final_peak1 / desiredFs", final_peak1 / desiredFs)
    # print("final_peak2 / desiredFs", final_peak2 / desiredFs)
    # print("final_peak3 / desiredFs", final_peak3 / desiredFs)
    # print("truelabel_index_1", index_1[truelabel_index_1] / desiredFs)
    # print("truelabel_index_2", index_2[truelabel_index_2] / desiredFs)
    # print("truelabel_index_3", index_3[truelabel_index_3] / desiredFs)
    # 计算索引的平均值，并取floor；如果没有1，则使用index的一半
    if len(final_peak1) > 0 and len(index_1[truelabel_index_1]) > 0:
        is_true = torch.isin(final_peak1, index_1[truelabel_index_1])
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

        is_true = torch.isin(final_peak2, index_2[truelabel_index_2])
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

        is_true = torch.isin(final_peak3, index_3[truelabel_index_3])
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

val_dataset_fold = TensorDataset(train_tensor, label_tensor)
val_dataset_fold = DataLoader(val_dataset_fold, batch_size=1, shuffle=False)
# 用于存储每次交叉验证的准确率
accuracies = []
proportions_of_eval_1 = []
proportions_of_eval_2 = []
proportions_of_eval_3 = []
# 设置NumPy的打印选项以显示整个数组
np.set_printoptions(threshold=np.inf)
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
        # dilation=216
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
        # print("enc1", enc1.numpy())
        enc1 = torch.floor(enc1 / 2**15)
        print("enc1", enc1.numpy())
        # print("self.pool(enc1).numpy()", self.pool(enc1).numpy())

        enc2 = self.relu1(self.enc_conv2(self.pool(enc1)))
        self._update_output_range('enc2', enc2)
        # print("enc2", enc2.numpy())
        enc2 = torch.floor(enc2 / 256)
        print("enc2", enc2.numpy())

        # enc2 = quantize_to_int20(enc2)
        enc3 = self.relu1(self.enc_conv3(self.pool(enc2)))
        # print("self.pool(enc2).numpy():", self.pool(enc2).numpy())
        self._update_output_range('enc3', enc3)
        # print("enc3", enc3.numpy())
        enc3 = torch.floor(enc3 / 256)
        print("enc3", enc3.numpy())

        # enc3 = quantize_to_int20(enc3)

        # 解码器
        dec0 = self.relu1(self.dec_conv0(enc3))
        self._update_output_range('dec0', dec0)
        print("dec0", dec0.numpy())
        dec0 = torch.floor(dec0 / 256)
        print("dec0", dec0.numpy())

        dec0_up = self.upconv2(dec0)
        self._update_output_range('dec0_up', dec0_up)
        print("dec0_up", dec0_up.numpy())
        dec0_up = torch.floor(dec0_up / 256)
        print("dec0_up", dec0_up.numpy())

        # dec0 = quantize_to_int20(dec0)
        dec1 = self.relu1(self.dec_conv1(torch.cat([enc2, dec0_up], dim=1)))
        self._update_output_range('dec1', dec1)
        print("dec1", dec1.numpy())
        dec1 = torch.floor(dec1 / 256)
        print("dec1", dec1.numpy())

        dec1_up = self.upconv1(dec1)
        self._update_output_range('dec1_up', dec1_up)
        print("dec1_up", dec1_up.numpy())
        dec1_up = torch.floor(dec1_up / 256)
        print("dec1_up", dec1_up.numpy())

        # dec1 = quantize_to_int20(dec1)
        dec2 = self.relu1(self.dec_conv2(torch.cat([enc1, dec1_up], dim=1)))
        self._update_output_range('dec2', dec2)
        print("dec2", dec2.numpy())
        dec2 = torch.floor(dec2 / 256)
        print("dec2", dec2.numpy())

        # dec2 = quantize_to_int20(dec2)
        dec3 = self.dec_conv3(dec2)
        self._update_output_range('dec3', dec3)
        print("dec3", dec3.numpy())

        dec3 = torch.floor(dec3 / 256)
        print("dec3", dec3.numpy())
        # dec3 = quantize_to_int20(dec3)
        print("output_ranges", output_ranges)
        dec3 = dec3.view(dec3.size(0), -1)
        # print("dec3.shape", dec3.shape)
        dec3 = dec3 * combined_tensor
        print("dec3", dec3.numpy())
        print("combined_tensor", combined_tensor)
        # dec3 = self.dequant(dec3)
        # self._save_to_excel()
        # self.output_ranges = []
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

model.load_state_dict(torch.load('last.pth'))
# 统计模型中的参数数量
total_params = sum(p.numel() for p in model.parameters())
print(f"Total parameters in the model: {total_params}")

with open('model_weights.txt', 'w') as f:
    f.write("Model Weights:\n")
    for name, param in model.named_parameters():
        f.write(f"Parameter: {name}\n")
        f.write(f"Value:\n{np.array2string(param.data.numpy(), threshold=sys.maxsize)}\n")
test_loader = val_dataset_fold

# Evaluate the model on test data
model.eval()
predictions = []
true_labels = []
datatest = []
accuracy_eval_list_1 = []
accuracy_eval_list_2 = []
accuracy_eval_list_3 = []
i = 0
with torch.no_grad():
    for data, target in test_loader:
        # if i == 2:
        #     break
        # elif i == 1:
        #     print("i", i)
        #     i = i + 1
        data, target = data.to(device), target.to(device)
        data = torch.round(data * (2**15 - 1)) # / 32767
            # print("data", data)
            # # 展平 data 数据并转换为 numpy 数组
            # data_flat = data.cpu().numpy().flatten()
            # # 将数据转换为 C 语言数组的字符串格式
            # data_string = ",\n".join(map(str, data_flat))
            #
            # # 将字符串写入 .h 文件
            # header_content = f"""
            # #ifndef INPUT_DATA_H
            # #define INPUT_DATA_H
            #
            # static float input_data[{len(data_flat)}] = {{
            # {data_string}
            # }};
            #
            # #endif // INPUT_DATA_H
            # """
            #
            # with open("picture.h", "w") as f:
            #     f.write(header_content)
            # # 初始化 DataNum
            # DataNum = len(data_flat)
            #
            # # 创建文本内容
            # lines = []
            # for idx, num in enumerate(data_flat):
            #     if num >= 0:
            #         lines.append(f"assign in_data_wire[{DataNum - 1 - idx}] = 'd{int(num)};")
            #     else:
            #         lines.append(f"assign in_data_wire[{DataNum - 1 - idx}] = -'d{int(abs(num))};")
            #
            # # 将内容写入文本文件
            # output_file = 'datanum.txt'
            # with open(output_file, 'w') as f:
            #     f.write("\n".join(lines))
            #
            # print(f"Data has been written to {output_file}")
        output = model(data)
        print("output", output)
        predicted = torch.sigmoid(output).round()
        print("predicted", predicted)
        predictions.extend(predicted)
        true_labels.extend(target)
        datatest.extend(data)
        for j in range(predicted.shape[0]):
            wave_eval_1 = check_accuracy(predicted[j], target[j][0], data[j][0])
            accuracy_eval_list_1.append(wave_eval_1[0])
            accuracy_eval_list_2.append(wave_eval_1[1])
            accuracy_eval_list_3.append(wave_eval_1[2])
        # else:
        #     i = i + 1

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

predictions = np.asarray(predictions)
true_labels = np.asarray(true_labels)
datatest = np.asarray(datatest)
predictions = predictions.reshape(-1, 128)
true_labels = true_labels.reshape(-1, 128)
datatest = datatest.reshape(-1, 128)
print(np.array(datatest).shape)

# # 遍历数组，绘制每一行的折线图
# for i in range(datatest.shape[0]):
#     fig = plt.figure(i)
#     plt.plot(np.arange(len(datatest[i]))/desiredFs, datatest[i])
#     plt.plot(np.arange(len(datatest[i]))/desiredFs, true_labels[i])
#     plt.plot(np.arange(len(datatest[i])) / desiredFs, predictions[i])
#
#     peak_1 = choose_peak(torch.from_numpy(predictions[i]), torch.from_numpy(datatest[i]), index_1)
#     peak_2 = choose_peak(torch.from_numpy(predictions[i]), torch.from_numpy(datatest[i]), index_2)
#     peak_3 = choose_peak(torch.from_numpy(predictions[i]), torch.from_numpy(datatest[i]), index_3)
#     final_peak1, final_peak2, final_peak3 = process_peaks(peak_1, peak_2, peak_3, desiredFs)
#
#     # 突出显示特定点
#     if len(final_peak1) > 0:
#         plt.plot(int(np.floor(final_peak1))/desiredFs, datatest[i][int(np.floor(final_peak1))], 'ro', label=f'Highlighted Point: {datatest[i][int(np.floor(final_peak1))]}')  # 'ro'表示红色圆点
#     if len(final_peak2) > 0:
#         plt.plot(int(np.floor(final_peak2))/desiredFs, datatest[i][int(np.floor(final_peak2))], 'ro', label=f'Highlighted Point: {datatest[i][int(np.floor(final_peak2 ))]}')  # 'ro'表示红色圆点
#     if len(final_peak3) > 0:
#         plt.plot(int(np.floor(final_peak3))/desiredFs, datatest[i][int(np.floor(final_peak3))], 'ro', label=f'Highlighted Point: {datatest[i][int(np.floor(final_peak3))]}')  # 'ro'表示红色圆点
# # 显示图像
# plt.show()
# 获取数据的总数
# combined_tensor = combined_tensor.int()
# DataNum = len(combined_tensor[0])
# print("DataNum", DataNum)
# # 创建一个空列表来存储生成的字符串
# output_lines = []
#
# # 遍历 combined_tensor 并生成对应的字符串
# for i in range(DataNum):
#     line = f"assign combined_tensor[{DataNum - 1 - i}] = 'd{combined_tensor[0][i]};"
#     output_lines.append(line)
#
# # 将结果输出为文本
# output_text = "\n".join(output_lines)
#
# # 将文本写入文件
# with open("combined_tensor.txt", "w") as file:
#     file.write(output_text)
#
# # 打印结果以便查看
# print(output_text)
# k=model.state_dict().keys()
# f=open("./network.h","w+")
# for name,parameters in model.named_parameters():
#     f.write("float "+name.replace(".","_"))
#     if (parameters.ndim==1):
#         f.write('[]={' + '\n')
#     else :
#         if (parameters.ndim==4):
#             f.write('[]['+str(parameters.shape[1]*parameters.shape[2]*parameters.shape[3])+']={' + '\n')
#         else:
#             f.write('[][' + str(parameters.shape[1]) + ']={' + '\n')
#     num=0
#     for ker in parameters.detach().numpy():
#         num+=1
#         f.write('{')
#         fl=ker.flat
#         for it in fl:
#             f.write(str(it))
#             if (fl.index!=ker.size):
#                 f.write(',')
#         f.write('}')
#         if (num!=parameters.shape[0]):
#             f.write(',' + '\n')
#         else:
#             f.write('\n')
#     f.write('};'+'\n')
# f.close()


# f=open("./picture.h","w+")
# f.write("float num"+str(test_loader.target[0].numpy())+\
# "[]["+str(test_loader.data[0].shape[1])+"]={\n")
# num=0
# for row in (test_loader.data[0].numpy()/255):
#     fl = row.flat
#     num+=1
#     f.write('{')
#     for it in fl:
#         f.write(str(it))
#         if (fl.index!=row.size):
#             f.write(',')
#         f.write('}')
#         if (num!=test_loader.data[0].shape[0]):
#             f.write(',' + '\n')
#         else:
#             f.write('\n')
# f.write('};'+'\n')
# f.close()
