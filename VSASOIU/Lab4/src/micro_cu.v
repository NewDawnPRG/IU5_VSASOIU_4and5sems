`timescale 1ns / 1ps

module micro_cu #(
    parameter UROM_WIDTH = 16,
    parameter UROM_DEPTH = 32,
    parameter UADDR_WIDTH = 5
)(
    input  wire                   clk,
    input  wire                   rst,
    input  wire [UADDR_WIDTH-1:0] opcode_addr,
    input  wire                   flag_z,

    output wire                   we_rf,
    output wire [2:0]             alu_ctrl
);
    reg [UROM_WIDTH-1:0] urom [0:UROM_DEPTH-1];

    initial begin
        $readmemb("microcode.bin", urom);
    end

    reg [UADDR_WIDTH-1:0] upc;

    wire [UROM_WIDTH-1:0] current_uinst = urom[upc];

    wire [UADDR_WIDTH-1:0] next_false = current_uinst[15:11];
    wire [UADDR_WIDTH-1:0] next_true  = current_uinst[10:6];
    wire [1:0]             cond       = current_uinst[5:4];

    assign we_rf    = current_uinst[3];
    assign alu_ctrl = current_uinst[2:0];

    always @(posedge clk) begin
        if (rst) begin
            upc <= 0;
        end
        else if (upc == 0) begin
            upc <= opcode_addr;
        end
        else begin
            case (cond)
                2'b00: upc <= next_false;
                2'b01: upc <= (!flag_z) ? next_true : next_false;
                2'b10: upc <= ( flag_z) ? next_true : next_false;
                default: upc <= next_false;
            endcase
        end
    end

endmodule
