`timescale 1ns / 1ps

module forwarding_unit #(
    parameter REG_ADDR_WIDTH = 4
)(
    input wire [REG_ADDR_WIDTH-1:0] ex_rs1,
    input wire [REG_ADDR_WIDTH-1:0] ex_rs2,

    input wire [REG_ADDR_WIDTH-1:0] prev_rd,
    input wire prev_we,

    output reg forward_a,
    output reg forward_b
);

    always @(*) begin

        forward_a = 1'b0;
        forward_b = 1'b0;

        if (prev_we && (prev_rd != 0)) begin

            if ((ex_rs1 != 0) && (ex_rs1 == prev_rd))
                forward_a = 1'b1;

            if ((ex_rs2 != 0) && (ex_rs2 == prev_rd))
                forward_b = 1'b1;

        end

    end

endmodule
