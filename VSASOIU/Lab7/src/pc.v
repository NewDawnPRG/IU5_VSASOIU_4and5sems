`timescale 1ns / 1ps

module pc #(
    parameter ADDR_WIDTH = 10
)(
    input wire clk,
    input wire rst,

    input wire pc_write,
    input wire jump_en,
    input wire [ADDR_WIDTH-1:0] jump_addr,

    output reg [ADDR_WIDTH-1:0] pc_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_out <= {ADDR_WIDTH{1'b0}};
        end
        else if (pc_write) begin
            if (jump_en)
                pc_out <= jump_addr;
            else
                pc_out <= pc_out + 1'b1;
        end
    end

endmodule
