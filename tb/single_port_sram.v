`timescale 1ns / 1ps
// 台架外置 SRAM 模型。读请求在采样沿取值，数据在两拍后返回。
module single_port_sram (
    input wire clk,
    input wire request,
    input wire write,
    input wire [7:0] address,
    input wire [11:0] data_in,
    output reg data_valid = 0,
    output reg [11:0] data_out
);
    reg [11:0] memory [0:255];
    reg [11:0] read_data;
    reg [11:0] second_stage;
    reg read_valid = 0;
    reg second_valid = 0;

    always @(posedge clk) begin
        read_valid <= request && !write;
        second_valid <= read_valid;
        data_valid <= second_valid;
        if (request && write)
            memory[address] <= data_in;
        if (request && !write)
            read_data <= memory[address];
        if (read_valid)
            second_stage <= read_data;
        if (second_valid)
            data_out <= second_stage;
    end
endmodule
