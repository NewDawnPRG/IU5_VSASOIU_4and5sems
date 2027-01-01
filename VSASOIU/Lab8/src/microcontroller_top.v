`timescale 1ns / 1ps

// SoC top-level: pipelined CPU + RAM + MMIO decoder + GPIO.
module microcontroller_top #(
    parameter DATA_WIDTH = 32,
    parameter PC_WIDTH = 10,
    parameter REG_ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,
    input wire [7:0] switches,
    output wire [7:0] leds,
    output wire halted
);

    pipelined_cpu #(
        .DATA_WIDTH(DATA_WIDTH),
        .PC_WIDTH(PC_WIDTH),
        .REG_ADDR_WIDTH(REG_ADDR_WIDTH)
    ) cpu_inst (
        .clk(clk),
        .rst(rst),
        .switches(switches),
        .leds(leds),
        .halted(halted)
    );

endmodule
