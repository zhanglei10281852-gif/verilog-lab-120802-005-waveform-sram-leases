`timescale 1ns / 1ps
module sram_timing_tb;
    reg clk = 0;
    always #5 clk = ~clk;

    reg req = 0;
    reg write = 0;
    reg [7:0] addr = 0;
    reg [11:0] data_in = 0;
    wire valid;
    wire [11:0] data_out;
    reg [1023:0] wave_path;
    reg [11:0] expected [0:2];
    integer expected_cycle [0:2];
    integer accepted = 0;
    integer returned = 0;
    integer clocks = 0;
    integer pattern;
    wire [7:0] first_addr = pattern == 0 ? 8'he0 : 8'hff;
    wire [7:0] second_addr = pattern == 0 ? 8'he1 : 8'h00;

    single_port_sram ram(clk, req, write, addr, data_in, valid, data_out);

    task request;
        input is_write;
        input [7:0] address;
        input [11:0] value;
        begin
            @(negedge clk);
            req = 1;
            write = is_write;
            addr = address;
            data_in = value;
            if (!is_write) begin
                expected[accepted] = value;
                expected_cycle[accepted] = clocks + 3;
                accepted = accepted + 1;
            end
        end
    endtask

    task idle_until;
        input integer cycles;
        begin
            @(negedge clk);
            req = 0;
            repeat (cycles) @(posedge clk);
        end
    endtask

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (req)
            $display("cycle=%0d write=%0d addr=%0d data_in=%h", clocks, write, addr, data_in);
        #1;
        if (valid) begin
            $display("cycle=%0d return=%h", clocks, data_out);
            if (returned >= accepted || data_out !== expected[returned] || clocks != expected_cycle[returned])
                $finish_and_return(1);
            returned = returned + 1;
        end
    end

    initial begin
        if (!$value$plusargs("case=%d", pattern) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        $dumpfile(wave_path);
        $dumpvars(0, sram_timing_tb);
        #1;
        request(1, first_addr, 12'hd31);
        request(1, second_addr, 12'h8a6);
        request(0, first_addr, 12'hd31);
        if (pattern != 0)
            request(1, first_addr, 12'hf5b);
        request(0, second_addr, 12'h8a6);
        request(0, first_addr, pattern == 0 ? 12'hd31 : 12'hf5b);
        idle_until(4);
        if (returned != 3)
            $finish_and_return(3);
        $display("read_returns=%0d", returned);
        $finish;
    end
endmodule
