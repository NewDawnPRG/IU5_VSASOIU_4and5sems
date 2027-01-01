`timescale 1ns / 1ps

// GPIO peripheral:
// - writing to GPIO stores the low byte in the LED output register;
// - reading from GPIO returns the current switch input value.
module gpio_port #(
    parameter DATA_WIDTH = 32
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  we,
    input  wire [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] data_out,

    input  wire [7:0] switches,
    output reg  [7:0] leds
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            leds <= 8'h00;
        else if (we)
            leds <= data_in[7:0];
    end

    assign data_out = {{(DATA_WIDTH-8){1'b0}}, switches};

endmodule
