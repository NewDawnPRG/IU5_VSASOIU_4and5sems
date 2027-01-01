`timescale 1ns / 1ps

module pipeline_control (
    input wire [3:0] opcode,

    output reg reg_write,
    output reg mem_read,
    output reg mem_write,

    output reg alu_src_imm,

    output reg [2:0] alu_ctrl,
    output reg [1:0] wb_sel,

    output reg is_jump,
    output reg is_halt
);

    localparam OP_NOP       = 4'b0000;
    localparam OP_SUB       = 4'b0001;
    localparam OP_OR        = 4'b0010;
    localparam OP_MOV       = 4'b0011;
    localparam OP_LDI       = 4'b0100;
    localparam OP_LOAD_RI   = 4'b0101;
    localparam OP_STORE_RI  = 4'b0110;
    localparam OP_LOAD_OFF  = 4'b0111;
    localparam OP_STORE_OFF = 4'b1000;
    localparam OP_JMP       = 4'b1001;
    localparam OP_ADD       = 4'b1010;
    localparam OP_HALT      = 4'b1111;

    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_IMM = 2'b10;

    always @(*) begin

        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;

        alu_src_imm = 1'b0;

        alu_ctrl = 3'b000;
        wb_sel = WB_ALU;

        is_jump = 1'b0;
        is_halt = 1'b0;

        case (opcode)

            OP_NOP: begin
            end

            OP_ADD: begin
                reg_write = 1'b1;
                alu_ctrl = 3'b000;
                wb_sel = WB_ALU;
            end

            OP_SUB: begin
                reg_write = 1'b1;
                alu_ctrl = 3'b001;
                wb_sel = WB_ALU;
            end

            OP_OR: begin
                reg_write = 1'b1;
                alu_ctrl = 3'b011;
                wb_sel = WB_ALU;
            end

            OP_MOV: begin
                reg_write = 1'b1;
                alu_ctrl = 3'b111;
                wb_sel = WB_ALU;
            end

            OP_LDI: begin
                reg_write = 1'b1;
                wb_sel = WB_IMM;
            end

            OP_LOAD_RI: begin
                reg_write = 1'b1;
                mem_read = 1'b1;

                alu_src_imm = 1'b1;
                alu_ctrl = 3'b000;

                wb_sel = WB_MEM;
            end

            OP_LOAD_OFF: begin
                reg_write = 1'b1;
                mem_read = 1'b1;

                alu_src_imm = 1'b1;
                alu_ctrl = 3'b000;

                wb_sel = WB_MEM;
            end

            OP_STORE_RI: begin
                mem_write = 1'b1;

                alu_src_imm = 1'b1;
                alu_ctrl = 3'b000;
            end

            OP_STORE_OFF: begin
                mem_write = 1'b1;

                alu_src_imm = 1'b1;
                alu_ctrl = 3'b000;
            end

            OP_JMP: begin
                is_jump = 1'b1;
            end

            OP_HALT: begin
                is_halt = 1'b1;
            end

            default: begin
            end

        endcase

    end

endmodule
