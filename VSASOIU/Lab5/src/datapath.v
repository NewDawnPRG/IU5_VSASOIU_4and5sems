`timescale 1ns / 1ps

module datapath #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,

    input wire we_rf,

    input wire [ADDR_WIDTH-1:0] read_addr1,
    input wire [ADDR_WIDTH-1:0] read_addr2,
    input wire [ADDR_WIDTH-1:0] write_addr,

    input wire [2:0] alu_ctrl,
    input wire alu_src_imm,

    input wire [DATA_WIDTH-1:0] imm_data,
    input wire [DATA_WIDTH-1:0] mem_data,

    input wire [1:0] wb_sel,

    output wire [DATA_WIDTH-1:0] alu_result_out,
    output wire [DATA_WIDTH-1:0] store_data_out,

    output wire flag_z,
    output wire flag_c
);

    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_IMM = 2'b10;

    wire [DATA_WIDTH-1:0] rf_data1;
    wire [DATA_WIDTH-1:0] rf_data2;

    wire [DATA_WIDTH-1:0] alu_b;
    wire [DATA_WIDTH-1:0] alu_result_wire;

    reg [DATA_WIDTH-1:0] writeback_data;

    assign alu_b = alu_src_imm ? imm_data : rf_data2;

    always @(*) begin
        case (wb_sel)
            WB_ALU: writeback_data = alu_result_wire;
            WB_MEM: writeback_data = mem_data;
            WB_IMM: writeback_data = imm_data;

            default: writeback_data = {DATA_WIDTH{1'b0}};
        endcase
    end

    register_file #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) rf_inst (
        .clk(clk),
        .rst(rst),

        .we(we_rf),

        .read_addr1(read_addr1),
        .read_addr2(read_addr2),
        .write_addr(write_addr),

        .write_data(writeback_data),

        .read_data1(rf_data1),
        .read_data2(rf_data2)
    );

    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alu_inst (
        .a(rf_data1),
        .b(alu_b),

        .alu_ctrl(alu_ctrl),

        .result(alu_result_wire),

        .flag_z(flag_z),
        .flag_c(flag_c)
    );

    assign alu_result_out = alu_result_wire;

    assign store_data_out = rf_data2;

endmodule
