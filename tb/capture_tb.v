`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset;
    reg [0:0] a;
    reg [0:0] b;
    reg [0:0] index_pulse;
    reg [0:0] reference_valid;
    reg [15:0] reference_position;
    reg [3:0] generation;
    reg [0:0] request;
    reg [0:0] urgent;
    reg [0:0] reverse;
    reg [15:0] start_pos;
    reg [15:0] end_pos;
    reg [7:0] ticket;
    reg [0:0] opt_ack;
    reg [0:0] cancel;
    reg [0:0] take;
    reg [0:0] prefer_normal;
    reg [0:0] row_reset;
    reg [0:0] row_a;
    reg [0:0] row_b;
    reg [0:0] row_index_pulse;
    reg [0:0] row_reference_valid;
    reg [15:0] row_reference_position;
    reg [3:0] row_generation;
    reg [0:0] row_request;
    reg [0:0] row_urgent;
    reg [0:0] row_reverse;
    reg [15:0] row_start_pos;
    reg [15:0] row_end_pos;
    reg [7:0] row_ticket;
    reg [0:0] row_opt_ack;
    reg [0:0] row_cancel;
    reg [0:0] row_take;
    reg [0:0] row_prefer_normal;

    reg clk = 0;
    always #5 clk = ~clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(a or b) begin
        #0.001;
        $display("raw group=0 ns=%0d a=%0d b=%0d", $time, a, b);
    end
    always @(index_pulse) begin
        #0.001;
        $display("raw group=1 ns=%0d index_pulse=%0d reference_valid=%0d reference_position=%0d generation=%0d", $time, index_pulse, reference_valid, reference_position, generation);
    end
    always @(request or ticket or urgent or start_pos or end_pos) begin
        #0.001;
        $display("raw group=2 ns=%0d request=%0d ticket=%0d urgent=%0d start_pos=%0d end_pos=%0d", $time, request, ticket, urgent, start_pos, end_pos);
    end
    always @(opt_ack) begin
        #0.001;
        $display("raw group=3 ns=%0d opt_ack=%0d take=%0d", $time, opt_ack, take);
    end

    initial begin
        reset = 0;
        a = 0;
        b = 0;
        index_pulse = 0;
        reference_valid = 0;
        reference_position = 0;
        generation = 0;
        request = 0;
        urgent = 0;
        reverse = 0;
        start_pos = 0;
        end_pos = 0;
        ticket = 0;
        opt_ack = 0;
        cancel = 0;
        take = 0;
        prefer_normal = 0;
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
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset,
                       row_a,
                       row_b,
                       row_index_pulse,
                       row_reference_valid,
                       row_reference_position,
                       row_generation,
                       row_request,
                       row_urgent,
                       row_reverse,
                       row_start_pos,
                       row_end_pos,
                       row_ticket,
                       row_opt_ack,
                       row_cancel,
                       row_take,
                       row_prefer_normal);
            if (read_fields == 18) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset = row_reset;
            a = row_a;
            b = row_b;
            index_pulse = row_index_pulse;
            reference_valid = row_reference_valid;
            reference_position = row_reference_position;
            generation = row_generation;
            request = row_request;
            urgent = row_urgent;
            reverse = row_reverse;
            start_pos = row_start_pos;
            end_pos = row_end_pos;
            ticket = row_ticket;
            opt_ack = row_opt_ack;
            cancel = row_cancel;
            take = row_take;
            prefer_normal = row_prefer_normal;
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
