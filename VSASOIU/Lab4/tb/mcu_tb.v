`timescale 1ns / 1ps

module mcu_tb;

    reg clk;
    reg rst;
    reg [4:0] opcode_addr;
    reg flag_z;

    wire we_rf;
    wire [2:0] alu_ctrl;

    micro_cu dut (
        .clk(clk),
        .rst(rst),
        .opcode_addr(opcode_addr),
        .flag_z(flag_z),
        .we_rf(we_rf),
        .alu_ctrl(alu_ctrl)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("mcu.vcd");
        $dumpvars(0, mcu_tb);

        clk = 0;
        rst = 1;
        opcode_addr = 5'b00100;
        flag_z = 1;

        #12 rst = 0;

        #80;

        flag_z = 0;

        #80;
        $finish;
    end

    always @(posedge clk) begin
        if (!rst) begin
            $display("t=%0t upc=%b cond=%b flag_z=%b we_rf=%b alu_ctrl=%b",
                     $time, dut.upc, dut.cond, flag_z, we_rf, alu_ctrl);
        end
    end

endmodule
