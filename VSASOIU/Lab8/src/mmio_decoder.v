`timescale 1ns / 1ps

// MMIO decoder for the 8-bit data address space.
// 0x00..0x7F -> RAM
// 0x80..0xFF -> GPIO
module mmio_decoder #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 8,
    parameter [ADDR_WIDTH-1:0] MMIO_BASE = 8'h80
)(
    input  wire                  cpu_we,
    input  wire [ADDR_WIDTH-1:0] cpu_addr,

    output wire                  we_ram,
    output wire                  we_gpio,

    input  wire [DATA_WIDTH-1:0] ram_data_out,
    input  wire [DATA_WIDTH-1:0] gpio_data_out,
    output wire [DATA_WIDTH-1:0] cpu_data_in
);

    wire is_mmio;

    assign is_mmio = (cpu_addr >= MMIO_BASE);

    assign we_ram  = cpu_we && !is_mmio;
    assign we_gpio = cpu_we &&  is_mmio;

    assign cpu_data_in = is_mmio ? gpio_data_out : ram_data_out;

endmodule
