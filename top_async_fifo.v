// Code your design here
`timescale 1ns/1ps
`include "write_fsm.v"
`include "fifo_async.v"
`include "read_fsm.v"

module top_async_fifo (
    input  wire        clkA,
    input  wire        clkB,
    input  wire        rst,
    output wire        wr_en,
    output wire        rd_en,
    output wire [7:0]  wr_data,
    output wire [7:0]  rd_data,
    output wire        full,
    output wire        empty,
    output wire [7:0]  captured_data,
    output wire        error_flag,
    output wire [31:0] match_count,
    output wire [31:0] err_count
);

    write_fsm u_wr_fsm (
        .clkA    (clkA),
        .rst     (rst),
        .full    (full),
        .wr_en   (wr_en),
        .wr_data (wr_data)
    );

    fifo_async #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(6)   // Depth = 64
    ) u_fifo (
        .clkA    (clkA),
        .clkB    (clkB),
        .rst     (rst),
        .wr_en   (wr_en),
        .wr_data (wr_data),
        .rd_en   (rd_en),
        .rd_data (rd_data),
        .full    (full),
        .empty   (empty)
    );

    read_fsm u_rd_fsm (
        .clkB          (clkB),
        .rst           (rst),
        .empty         (empty),
        .rd_data       (rd_data),
        .rd_en         (rd_en),
        .captured_data (captured_data),
        .error_flag    (error_flag),
        .match_count   (match_count),
        .err_count     (err_count)
    );

endmodule