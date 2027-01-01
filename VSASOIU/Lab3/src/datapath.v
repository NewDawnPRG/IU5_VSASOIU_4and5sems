`timescale 1ns / 1ps

module datapath #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 4
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  we,
    input  wire [ADDR_WIDTH-1:0] read_addr1,
    input  wire [ADDR_WIDTH-1:0] read_addr2,
    input  wire [ADDR_WIDTH-1:0] write_addr,
    input  wire [2:0]            alu_ctrl,

    output wire [DATA_WIDTH-1:0] alu_result_out,
    output wire                  flag_z,
    output wire                  flag_c
);

    wire [DATA_WIDTH-1:0] rf_data1;
    wire [DATA_WIDTH-1:0] rf_data2;
    wire [DATA_WIDTH-1:0] alu_result_wire;

    register_file #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) rf_inst (
        .clk        (clk),
        .rst        (rst),
        .we         (we),
        .read_addr1 (read_addr1),
        .read_addr2 (read_addr2),
        .write_addr (write_addr),
        .write_data (alu_result_wire),
        .read_data1 (rf_data1),
        .read_data2 (rf_data2)
    );

    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alu_inst (
        .a        (rf_data1),
        .b        (rf_data2),
        .alu_ctrl (alu_ctrl),
        .result   (alu_result_wire),
        .flag_z   (flag_z),
        .flag_c   (flag_c)
    );

    assign alu_result_out = alu_result_wire;

endmodule
