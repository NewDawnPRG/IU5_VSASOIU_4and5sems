`timescale 1ns / 1ps

module control_unit #(
    parameter OPCODE_WIDTH = 4
)(
    input  wire                    clk,
    input  wire                    rst,
    input  wire [OPCODE_WIDTH-1:0] opcode,

    output reg                     we_rf,
    output reg  [2:0]              alu_ctrl
);

    localparam STATE_FETCH   = 2'd0;
    localparam STATE_DECODE  = 2'd1;
    localparam STATE_EXECUTE = 2'd2;

    localparam OP_SUB = 4'b0001;
    localparam OP_OR  = 4'b0010;
    localparam OP_MOV = 4'b0011;

    reg [1:0] current_state, next_state;

    always @(posedge clk or posedge rst) begin
        if (rst) current_state <= STATE_FETCH;
        else     current_state <= next_state;
    end

    always @(*) begin
        next_state = current_state;

        case (current_state)
            STATE_FETCH:  next_state = STATE_DECODE;
            STATE_DECODE: next_state = STATE_EXECUTE;
            STATE_EXECUTE: next_state = STATE_FETCH;
            default:      next_state = STATE_FETCH;
        endcase
    end

    always @(*) begin
        we_rf = 1'b0;
        alu_ctrl = 3'b000;

        case (current_state)
            STATE_EXECUTE: begin
                case (opcode)
                    OP_SUB: begin
                        we_rf    = 1'b1;
                        alu_ctrl = 3'b001;
                    end
                    OP_OR: begin
                        we_rf    = 1'b1;
                        alu_ctrl = 3'b011;
                    end
                    OP_MOV: begin
                        we_rf    = 1'b1;
                        alu_ctrl = 3'b111;
                    end
                    default: begin
                        we_rf    = 1'b0;
                        alu_ctrl = 3'b000;
                    end
                endcase
            end
        endcase
    end

endmodule
