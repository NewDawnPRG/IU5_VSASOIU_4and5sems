`timescale 1ns / 1ps

module alu #(
    parameter DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] a,
    input  wire [DATA_WIDTH-1:0] b,
    input  wire [2:0]            alu_ctrl,

    output reg  [DATA_WIDTH-1:0] result,
    output wire                  flag_z,
    output reg                   flag_c
);

    localparam ALU_ADD    = 3'b000;
    localparam ALU_SUB    = 3'b001;
    localparam ALU_AND    = 3'b010;
    localparam ALU_OR     = 3'b011;
    localparam ALU_NOT    = 3'b100;
    localparam ALU_CMP    = 3'b101;
    localparam ALU_RSUB   = 3'b110;
    localparam ALU_PASS_A = 3'b111;

    reg [DATA_WIDTH:0] tmp;

    always @(*) begin
        result = {DATA_WIDTH{1'b0}};
        flag_c = 1'b0;
        tmp    = {(DATA_WIDTH+1){1'b0}};

        case (alu_ctrl)
            ALU_ADD: begin
                tmp    = {1'b0, a} + {1'b0, b};
                result = tmp[DATA_WIDTH-1:0];
                flag_c = tmp[DATA_WIDTH];
            end
            ALU_SUB: begin
                tmp    = {1'b0, a} - {1'b0, b};
                result = tmp[DATA_WIDTH-1:0];
                flag_c = tmp[DATA_WIDTH];
            end
            ALU_RSUB: begin
                tmp    = {1'b0, b} - {1'b0, a};
                result = tmp[DATA_WIDTH-1:0];
                flag_c = tmp[DATA_WIDTH];
            end
            ALU_AND: result = a & b;
            ALU_OR:  result = a | b;
            ALU_NOT: result = ~a;
            ALU_CMP: begin
                result = (a < b) ? {{(DATA_WIDTH-1){1'b0}}, 1'b1}
                                 : {DATA_WIDTH{1'b0}};
                flag_c = 1'b0;
            end
            ALU_PASS_A: begin
                result = a;
                flag_c = 1'b0;
            end
            default: begin
                result = {DATA_WIDTH{1'b0}};
                flag_c = 1'b0;
            end
        endcase
    end

    assign flag_z = (result == {DATA_WIDTH{1'b0}});

endmodule
