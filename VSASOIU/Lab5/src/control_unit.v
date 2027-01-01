`timescale 1ns / 1ps

module control_unit #(
    parameter OPCODE_WIDTH = 4
)(
    input wire clk,
    input wire rst,

    input wire [OPCODE_WIDTH-1:0] opcode,

    output reg we_rf,
    output reg [2:0] alu_ctrl,

    output reg mem_we,
    output reg alu_src_imm,
    output reg [1:0] wb_sel,

    output reg pc_write,
    output reg jump_en,
    output reg [9:0] unused_addr,

    output reg ir_write,
    output reg halted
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
    localparam OP_HALT      = 4'b1111;

    localparam STATE_FETCH     = 3'd0;
    localparam STATE_EXECUTE   = 3'd1;
    localparam STATE_MEM_READ  = 3'd2;
    localparam STATE_MEM_WRITE = 3'd3;
    localparam STATE_HALT      = 3'd4;

    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_IMM = 2'b10;

    reg [2:0] current_state;
    reg [2:0] next_state;

    always @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= STATE_FETCH;
        else
            current_state <= next_state;
    end

    always @(*) begin

        next_state = current_state;

        case (current_state)

            STATE_FETCH: begin
                next_state = STATE_EXECUTE;
            end

            STATE_EXECUTE: begin

                case (opcode)

                    OP_LOAD_RI,
                    OP_LOAD_OFF:
                        next_state = STATE_MEM_READ;

                    OP_STORE_RI,
                    OP_STORE_OFF:
                        next_state = STATE_MEM_WRITE;

                    OP_HALT:
                        next_state = STATE_HALT;

                    default:
                        next_state = STATE_FETCH;

                endcase

            end

            STATE_MEM_READ:
                next_state = STATE_FETCH;

            STATE_MEM_WRITE:
                next_state = STATE_FETCH;

            STATE_HALT:
                next_state = STATE_HALT;

            default:
                next_state = STATE_FETCH;

        endcase

    end

    always @(*) begin

        we_rf       = 1'b0;
        alu_ctrl    = 3'b000;

        mem_we      = 1'b0;
        alu_src_imm = 1'b0;
        wb_sel      = WB_ALU;

        pc_write    = 1'b0;
        jump_en     = 1'b0;

        ir_write    = 1'b0;
        halted      = 1'b0;

        unused_addr = 10'b0;

        case (current_state)

            STATE_FETCH: begin
                ir_write = 1'b1;
                pc_write = 1'b1;
            end

            STATE_EXECUTE: begin

                case (opcode)

                    OP_SUB: begin
                        we_rf    = 1'b1;
                        alu_ctrl = 3'b001;
                        wb_sel   = WB_ALU;
                    end

                    OP_OR: begin
                        we_rf    = 1'b1;
                        alu_ctrl = 3'b011;
                        wb_sel   = WB_ALU;
                    end

                    OP_MOV: begin
                        we_rf    = 1'b1;
                        alu_ctrl = 3'b111;
                        wb_sel   = WB_ALU;
                    end

                    OP_LDI: begin
                        we_rf  = 1'b1;
                        wb_sel = WB_IMM;
                    end

                    OP_LOAD_RI,
                    OP_STORE_RI: begin
                        alu_ctrl    = 3'b000;
                        alu_src_imm = 1'b1;
                    end

                    OP_LOAD_OFF,
                    OP_STORE_OFF: begin
                        alu_ctrl    = 3'b000;
                        alu_src_imm = 1'b1;
                    end

                    OP_JMP: begin
                        pc_write = 1'b1;
                        jump_en  = 1'b1;
                    end

                    default: begin
                        we_rf = 1'b0;
                    end

                endcase

            end

            STATE_MEM_READ: begin
                we_rf       = 1'b1;
                wb_sel      = WB_MEM;

                alu_ctrl    = 3'b000;
                alu_src_imm = 1'b1;
            end

            STATE_MEM_WRITE: begin
                mem_we      = 1'b1;

                alu_ctrl    = 3'b000;
                alu_src_imm = 1'b1;
            end

            STATE_HALT: begin
                halted = 1'b1;
            end

            default: begin

            end

        endcase

    end

endmodule
