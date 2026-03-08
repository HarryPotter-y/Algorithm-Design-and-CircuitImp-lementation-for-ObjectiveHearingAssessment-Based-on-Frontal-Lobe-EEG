`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/06 15:49:33
// Design Name: 
// Module Name: PE_array
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module PE_array
#(datawidth = 16, PE_num = 1, mac_num = 5, sum_num = PE_num * mac_num)
(
//    input logic rst_n       ,
    input logic [PE_num - 1:0]mode   ,
    input logic signed[datawidth - 1:0]data[sum_num - 1:0]    ,
    input logic signed[datawidth - 1:0]weight[sum_num - 1:0]  ,
    output logic signed[2 * datawidth - 1:0]sum[PE_num - 1:0]
    );
 
//    genvar i;  // 声明 genvar 变量
//    generate
//        for (i = 0; i < PE_num; i = i + 1) begin : pe_gen
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE        
//        (
////            .rst_n(rst_n)     ,
//            .mode(mode[i])    ,
//            .data(data[((i + 1) * mac_num - 1)-:mac_num])   ,
//            .weight(weight[((i + 1) * mac_num - 1)-:mac_num]),
//            .sum(sum[i])
//            );
//        end
//    endgenerate      
    logic signed[datawidth - 1:0]data_0[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_1[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_2[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_3[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_4[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_5[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_6[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_7[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_8[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_9[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_10[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_11[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_12[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_13[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_14[mac_num - 1:0];
//    logic signed[datawidth - 1:0]data_15[mac_num - 1:0];
    
    logic signed[datawidth - 1:0]weight_0[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_1[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_2[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_3[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_4[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_5[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_6[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_7[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_8[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_9[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_10[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_11[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_12[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_13[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_14[mac_num - 1:0];
//    logic signed[datawidth - 1:0]weight_15[mac_num - 1:0];       

    genvar i;  // 声明 genvar 变量
    generate
        for (i = 0; i < mac_num; i = i + 1) begin : pe_gen
            assign weight_0[i] = weight[i];
            assign data_0[i] = data[i];
//            assign weight_1[i] = weight[i + 5];
//            assign data_1[i] = data[i + 5];
//            assign weight_2[i] = weight[i + 10];
//            assign data_2[i] = data[i + 10];                                
//            assign weight_3[i] = weight[i + 15];
//            assign data_3[i] = data[i + 15];
//            assign weight_4[i] = weight[i + 20];
//            assign data_4[i] = data[i + 20];
//            assign weight_5[i] = weight[i + 25];
//            assign data_5[i] = data[i + 25];
//            assign weight_6[i] = weight[i + 30];
//            assign data_6[i] = data[i + 30];
//            assign weight_7[i] = weight[i + 35];
//            assign data_7[i] = data[i + 35];
//            assign weight_8[i] = weight[i + 40];
//            assign data_8[i] = data[i + 40];
//            assign weight_9[i] = weight[i + 45];
//            assign data_9[i] = data[i + 45];
//            assign weight_10[i] = weight[i + 50];
//            assign data_10[i] = data[i + 50];
//            assign weight_11[i] = weight[i + 55];
//            assign data_11[i] = data[i + 55];
//            assign weight_12[i] = weight[i + 60];
//            assign data_12[i] = data[i + 60];
//            assign weight_13[i] = weight[i + 65];
//            assign data_13[i] = data[i + 65];
//            assign weight_14[i] = weight[i + 70];
//            assign data_14[i] = data[i + 70];
//            assign weight_15[i] = weight[i + 75];
//            assign data_15[i] = data[i + 75];          
        end
    endgenerate  

        PE
        #(.datawidth(datawidth), .mac_num(mac_num))
        u_PE_0        
        (
            .mode(mode[0])    ,
            .data(data_0)   ,
            .weight(weight_0),
            .sum(sum[0])
            );

//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_1        
//        (
//            .mode(mode[1])      ,
//            .data(data_1)       ,
//            .weight(weight_1)   ,
//            .sum(sum[1])
//            );

//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_2        
//        (
//            .mode(mode[2])    ,
//            .data(data_2)   ,
//            .weight(weight_2),
//            .sum(sum[2])
//            );

//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_3        
//        (
//            .mode(mode[3])    ,
//            .data(data_3)   ,
//            .weight(weight_3),
//            .sum(sum[3])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_4        
//        (
//            .mode(mode[4])    ,
//            .data(data_4)   ,
//            .weight(weight_4),
//            .sum(sum[4])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_5        
//        (
//            .mode(mode[5])    ,
//            .data(data_5)   ,
//            .weight(weight_5),
//            .sum(sum[5])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_6        
//        (
//            .mode(mode[6])    ,
//            .data(data_6)   ,
//            .weight(weight_6),
//            .sum(sum[6])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_7        
//        (
//            .mode(mode[7])    ,
//            .data(data_7)   ,
//            .weight(weight_7),
//            .sum(sum[7])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_8        
//        (
//            .mode(mode[8])    ,
//            .data(data_8)   ,
//            .weight(weight_8),
//            .sum(sum[8])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_9        
//        (
//            .mode(mode[9])    ,
//            .data(data_9)   ,
//            .weight(weight_9),
//            .sum(sum[9])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_10        
//        (
//            .mode(mode[10])    ,
//            .data(data_10)   ,
//            .weight(weight_10),
//            .sum(sum[10])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_11        
//        (
//            .mode(mode[11])    ,
//            .data(data_11)   ,
//            .weight(weight_11),
//            .sum(sum[11])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_12        
//        (
//            .mode(mode[12])    ,
//            .data(data_12)   ,
//            .weight(weight_12),
//            .sum(sum[12])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_13        
//        (
//            .mode(mode[13])    ,
//            .data(data_13)   ,
//            .weight(weight_13),
//            .sum(sum[13])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_14        
//        (
//            .mode(mode[14])     ,
//            .data(data_14)      ,
//            .weight(weight_14)  ,
//            .sum(sum[14])
//            );
            
//        PE
//        #(.datawidth(datawidth), .mac_num(mac_num))
//        u_PE_15        
//        (
//            .mode(mode[15])     ,
//            .data(data_15)      ,
//            .weight(weight_15)  ,
//            .sum(sum[15])
//            );                                                                                                                                                                
endmodule
