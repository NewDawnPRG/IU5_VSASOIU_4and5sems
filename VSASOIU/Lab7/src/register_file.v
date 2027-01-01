`timescale 1ns / 1ps

module register_file #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 4
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  we,

    input  wire [ADDR_WIDTH-1:0] read_addr1,
    input  wire [ADDR_WIDTH-1:0] read_addr2,
    input  wire [ADDR_WIDTH-1:0] write_addr,

    input  wire [DATA_WIDTH-1:0] write_data,

    output wire [DATA_WIDTH-1:0] read_data1,
    output wire [DATA_WIDTH-1:0] read_data2
);

    reg [DATA_WIDTH-1:0] registers [0:(1<<ADDR_WIDTH)-1];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < (1<<ADDR_WIDTH); i = i + 1)
                registers[i] <= {DATA_WIDTH{1'b0}};
        end
        else if (we) begin
            if (write_addr != {ADDR_WIDTH{1'b0}})
                registers[write_addr] <= write_data;
        end
    end

    assign read_data1 = (read_addr1 == {ADDR_WIDTH{1'b0}})
                      ? {DATA_WIDTH{1'b0}}
                      : registers[read_addr1];

    assign read_data2 = (read_addr2 == {ADDR_WIDTH{1'b0}})
                      ? {DATA_WIDTH{1'b0}}
                      : registers[read_addr2];

endmodule
