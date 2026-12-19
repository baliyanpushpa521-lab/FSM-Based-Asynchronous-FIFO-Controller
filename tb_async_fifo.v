// Code your testbench here
// or browse Examples
`timescale 1ns/1ps

module tb_async_fifo;

    reg clkA, clkB, rst;
    wire wr_en, rd_en, full, empty, error_flag;
    wire [7:0]  wr_data, rd_data, captured_data;
    wire [31:0] match_count, err_count;

    real half_period_A;
    real half_period_B;

    top_async_fifo dut (
        .clkA          (clkA),
        .clkB          (clkB),
        .rst           (rst),
        .wr_en         (wr_en),
        .rd_en         (rd_en),
        .wr_data       (wr_data),
        .rd_data       (rd_data),
        .full          (full),
        .empty         (empty),
        .captured_data (captured_data),
        .error_flag    (error_flag),
        .match_count   (match_count),
        .err_count     (err_count)
    );

    initial begin
        clkA = 1'b0;
        forever #(half_period_A) clkA = ~clkA;
    end

    initial begin
        clkB = 1'b0;
        forever #(half_period_B) clkB = ~clkB;
    end
    always @(posedge clkA) begin
        if (!rst && full && wr_en)
            $display("[ASSERT FAIL] Time %0t: Attempted WRITE while FIFO FULL!", $time);
    end

    always @(posedge clkB) begin
        if (!rst && empty && rd_en)
            $display("[ASSERT FAIL] Time %0t: Attempted READ while FIFO EMPTY!", $time);
    end

    task run_scenario(
        input [255:0] name,
        input real    hpA,
        input real    hpB,
        input integer run_time_ns
    );
        begin
            half_period_A = hpA;
            half_period_B = hpB;
            rst = 1'b1;
            $display("Running %0s", name);
            $display("clkA half-period = %0.3f ns | clkB half-period = %0.3f ns", hpA, hpB);
          
            #50;
            rst = 1'b0;
            #(run_time_ns);
            $display("[%0s DONE] Verified Matches = %0d | Errors = %0d | FULL = %b | EMPTY = %b",
                     name, match_count, err_count, full, empty);
        end
    endtask

    initial begin

        $dumpfile("async_fifo_sim.vcd");
        $dumpvars(0, tb_async_fifo);

        half_period_A = 5.0;
        half_period_B = 5.0;

        // Case 1 = clkA = 100 MHz, clkB = 100 MHz
       run_scenario("CASE 1: 100MHz WR / 100MHz RD", 5.0,   5.0,   4000);

        // Case 2 = clkA = 100 MHz, clkB = 75 MHz
       run_scenario("CASE 2: 100MHz WR / 75MHz RD",  5.0,   6.667, 6000);

        // Case 3 = clkA = 75 MHz, clkB = 100 MHz
       run_scenario("CASE 3: 75MHz WR / 100MHz RD",  6.667, 5.0,   4000);

        $display("\nAll 3 scenarios completed.");
        $finish;
    end

endmodule