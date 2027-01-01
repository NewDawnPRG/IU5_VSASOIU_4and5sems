`timescale 1ns / 1ps

module instruction_rom #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 10
)(
    input wire [ADDR_WIDTH-1:0] addr,
    output wire [DATA_WIDTH-1:0] instruction
);

    localparam DEPTH = (1 << ADDR_WIDTH);

    reg [DATA_WIDTH-1:0] rom_array [0:DEPTH-1];

    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            rom_array[i] = {DATA_WIDTH{1'b0}};

        $readmemb("program.bin", rom_array);
    end

    assign instruction = rom_array[addr];

endmodule