`timescale 1ns / 1ps

module cu_tb;

    parameter OPCODE_WIDTH = 4;

    reg clk;
    reg rst;
    reg [OPCODE_WIDTH-1:0] opcode;

    wire we_rf;
    wire [2:0] alu_ctrl;

    control_unit #(.OPCODE_WIDTH(OPCODE_WIDTH)) dut (
        .clk(clk),
        .rst(rst),
        .opcode(opcode),
        .we_rf(we_rf),
        .alu_ctrl(alu_ctrl)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("cu_waves.vcd");
        $dumpvars(0, cu_tb);

        clk = 0; rst = 1; opcode = 0;
        #15 rst = 0;

        $display("=== TEST 1: SUB ===");
        opcode = 4'b0001;
        #30;

        $display("=== TEST 2: OR ===");
        opcode = 4'b0010;
        #30;

        $display("=== TEST 3: MOV ===");
        opcode = 4'b0011;
        #30;

        $display("=== TEST 4: INVALID ===");
        opcode = 4'b1111;
        #30;

        $display("Tests finished.");
        #20 $finish;
    end

endmodule
