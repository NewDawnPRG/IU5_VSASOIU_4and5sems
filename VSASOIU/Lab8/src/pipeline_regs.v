`timescale 1ns / 1ps

module reg_if_id #(
    parameter INSTR_WIDTH = 32,
    parameter ADDR_WIDTH = 10
)(
    input wire clk,
    input wire rst,
    input wire stall,
    input wire flush,

    input wire [ADDR_WIDTH-1:0] if_pc,
    input wire [INSTR_WIDTH-1:0] if_instr,

    output reg [ADDR_WIDTH-1:0] id_pc,
    output reg [INSTR_WIDTH-1:0] id_instr
);

    always @(posedge clk) begin
        if (rst || flush) begin
            id_pc    <= {ADDR_WIDTH{1'b0}};
            id_instr <= {INSTR_WIDTH{1'b0}};
        end else if (!stall) begin
            id_pc    <= if_pc;
            id_instr <= if_instr;
        end
    end

endmodule

module reg_id_ex #(
    parameter DATA_WIDTH = 32,
    parameter INSTR_WIDTH = 32,
    parameter ADDR_WIDTH = 10,
    parameter REG_ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,
    input wire stall,
    input wire flush,

    input wire [ADDR_WIDTH-1:0] id_pc,
    input wire [INSTR_WIDTH-1:0] id_instr,

    input wire [REG_ADDR_WIDTH-1:0] id_rd,
    input wire [REG_ADDR_WIDTH-1:0] id_rs1,
    input wire [REG_ADDR_WIDTH-1:0] id_rs2,

    input wire [DATA_WIDTH-1:0] id_data1,
    input wire [DATA_WIDTH-1:0] id_data2,
    input wire [DATA_WIDTH-1:0] id_imm,

    input wire id_reg_write,
    input wire id_mem_read,
    input wire id_mem_write,
    input wire id_alu_src_imm,

    input wire [2:0] id_alu_ctrl,
    input wire [1:0] id_wb_sel,

    input wire id_is_jump,
    input wire id_is_halt,

    output reg [ADDR_WIDTH-1:0] ex_pc,
    output reg [INSTR_WIDTH-1:0] ex_instr,

    output reg [REG_ADDR_WIDTH-1:0] ex_rd,
    output reg [REG_ADDR_WIDTH-1:0] ex_rs1,
    output reg [REG_ADDR_WIDTH-1:0] ex_rs2,

    output reg [DATA_WIDTH-1:0] ex_data1,
    output reg [DATA_WIDTH-1:0] ex_data2,
    output reg [DATA_WIDTH-1:0] ex_imm,

    output reg ex_reg_write,
    output reg ex_mem_read,
    output reg ex_mem_write,
    output reg ex_alu_src_imm,

    output reg [2:0] ex_alu_ctrl,
    output reg [1:0] ex_wb_sel,

    output reg ex_is_jump,
    output reg ex_is_halt
);

    always @(posedge clk) begin
        if (rst || flush) begin
            ex_pc          <= 0;
            ex_instr       <= 0;
            ex_rd          <= 0;
            ex_rs1         <= 0;
            ex_rs2         <= 0;
            ex_data1       <= 0;
            ex_data2       <= 0;
            ex_imm         <= 0;
            ex_reg_write   <= 0;
            ex_mem_read    <= 0;
            ex_mem_write   <= 0;
            ex_alu_src_imm <= 0;
            ex_alu_ctrl    <= 0;
            ex_wb_sel      <= 0;
            ex_is_jump     <= 0;
            ex_is_halt     <= 0;
        end else if (!stall) begin
            ex_pc          <= id_pc;
            ex_instr       <= id_instr;
            ex_rd          <= id_rd;
            ex_rs1         <= id_rs1;
            ex_rs2         <= id_rs2;
            ex_data1       <= id_data1;
            ex_data2       <= id_data2;
            ex_imm         <= id_imm;
            ex_reg_write   <= id_reg_write;
            ex_mem_read    <= id_mem_read;
            ex_mem_write   <= id_mem_write;
            ex_alu_src_imm <= id_alu_src_imm;
            ex_alu_ctrl    <= id_alu_ctrl;
            ex_wb_sel      <= id_wb_sel;
            ex_is_jump     <= id_is_jump;
            ex_is_halt     <= id_is_halt;
        end
    end

endmodule
