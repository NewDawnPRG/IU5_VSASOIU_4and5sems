`timescale 1ns / 1ps

// Main instruction memory with a configurable access latency.
// One request returns two adjacent 32-bit instructions (one cache block).
module slow_rom #(
    parameter ADDR_WIDTH   = 10,
    parameter DATA_WIDTH   = 32,
    parameter MISS_PENALTY = 7,
    parameter INIT_FILE    = "sim/program.bin"
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  req,
    input  wire [ADDR_WIDTH-1:0] addr,

    output wire [DATA_WIDTH-1:0] data0,
    output wire [DATA_WIDTH-1:0] data1,
    output wire                  ready
);

    localparam DEPTH = (1 << ADDR_WIDTH);

    reg [DATA_WIDTH-1:0] rom_array [0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] request_addr;
    reg [15:0] wait_counter;
    reg busy;

    integer i;
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            rom_array[i] = {DATA_WIDTH{1'b0}};

        $readmemb(INIT_FILE, rom_array);
    end

    // ready becomes high after exactly MISS_PENALTY clock intervals from
    // acceptance of req. The cache samples the data on the following edge.
    assign ready = busy && (wait_counter >= (MISS_PENALTY - 1));

    assign data0 = rom_array[request_addr];
    assign data1 = rom_array[request_addr + 1'b1];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            request_addr <= {ADDR_WIDTH{1'b0}};
            wait_counter <= 16'd0;
            busy         <= 1'b0;
        end else begin
            if (!busy) begin
                if (req) begin
                    request_addr <= addr;
                    wait_counter <= 16'd0;
                    busy         <= 1'b1;
                end
            end else if (ready) begin
                busy <= 1'b0;
            end else begin
                wait_counter <= wait_counter + 1'b1;
            end
        end
    end

endmodule
