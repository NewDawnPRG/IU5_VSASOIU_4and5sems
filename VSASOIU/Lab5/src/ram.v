`timescale 1ns / 1ps

module data_ram #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 10,
    parameter INIT_TEST_DATA = 1
)(
    input wire clk,
    input wire we,

    input wire [ADDR_WIDTH-1:0] addr,

    input wire [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] data_out
);

    localparam DEPTH = (1 << ADDR_WIDTH);

    reg [DATA_WIDTH-1:0] ram_array [0:DEPTH-1];

    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            ram_array[i] = {DATA_WIDTH{1'b0}};

        if (INIT_TEST_DATA && DEPTH > 105) begin
            ram_array[100] = 32'd25;
            ram_array[105] = 32'd40;
        end
    end

    always @(posedge clk) begin
        if (we)
            ram_array[addr] <= data_in;
    end

    assign data_out = ram_array[addr];

endmodule
