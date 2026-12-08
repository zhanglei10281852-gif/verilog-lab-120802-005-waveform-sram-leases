`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset;
    reg [0:0] sample_valid;
    reg [11:0] sample;
    reg [15:0] seq;
    reg [0:0] req;
    reg [0:0] endpoint;
    reg [7:0] ticket;
    reg [15:0] trigger;
    reg [6:0] before;
    reg [6:0] after;
    reg [9:0] deadline;
    reg [0:0] take_a;
    reg [0:0] take_b;
    reg [0:0] cancel;
    reg [0:0] row_reset;
    reg [0:0] row_sample_valid;
    reg [11:0] row_sample;
    reg [15:0] row_seq;
    reg [0:0] row_req;
    reg [0:0] row_endpoint;
    reg [7:0] row_ticket;
    reg [15:0] row_trigger;
    reg [6:0] row_before;
    reg [6:0] row_after;
    reg [9:0] row_deadline;
    reg [0:0] row_take_a;
    reg [0:0] row_take_b;
    reg [0:0] row_cancel;

    reg clk = 0;
    always #5 clk = ~clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(req or endpoint or ticket or trigger or before or after or deadline) begin
        #0.001;
        $display("raw group=0 ns=%0d req=%0d endpoint=%0d ticket=%0d trigger=%0d before=%0d after=%0d deadline=%0d", $time, req, endpoint, ticket, trigger, before, after, deadline);
    end
    always @(cancel) begin
        #0.001;
        $display("raw group=1 ns=%0d cancel=%0d endpoint=%0d ticket=%0d", $time, cancel, endpoint, ticket);
    end
    always @(take_a) begin
        #0.001;
        $display("raw group=2 ns=%0d take_a=%0d take_b=%0d", $time, take_a, take_b);
    end

    initial begin
        reset = 0;
        sample_valid = 0;
        sample = 0;
        seq = 0;
        req = 0;
        endpoint = 0;
        ticket = 0;
        trigger = 0;
        before = 0;
        after = 0;
        deadline = 0;
        take_a = 0;
        take_b = 0;
        cancel = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset,
                       row_sample_valid,
                       row_sample,
                       row_seq,
                       row_req,
                       row_endpoint,
                       row_ticket,
                       row_trigger,
                       row_before,
                       row_after,
                       row_deadline,
                       row_take_a,
                       row_take_b,
                       row_cancel);
            if (read_fields == 15) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset = row_reset;
            sample_valid = row_sample_valid;
            sample = row_sample;
            seq = row_seq;
            req = row_req;
            endpoint = row_endpoint;
            ticket = row_ticket;
            trigger = row_trigger;
            before = row_before;
            after = row_after;
            deadline = row_deadline;
            take_a = row_take_a;
            take_b = row_take_b;
            cancel = row_cancel;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
