`timescale 1ns / 1ps

module system_tb;

    reg clk;
    reg rst;

    cpu_top dut (
        .clk(clk),
        .rst(rst)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("system.vcd");
        $dumpvars(0, system_tb);

        clk = 0;
        rst = 1;

        #20 rst = 0;

        $display("================================");
        $display("CPU STARTED");
        $display("================================");

        wait (dut.halted == 1'b1);

        #10;

        $display("");
        $display("========== CPU RESULTS ==========");

        $display("R1 = %d",
            dut.datapath_inst.rf_inst.registers[1]);

        $display("R2 = %d",
            dut.datapath_inst.rf_inst.registers[2]);

        $display("R3 = %d",
            dut.datapath_inst.rf_inst.registers[3]);

        $display("R4 = %d",
            dut.datapath_inst.rf_inst.registers[4]);

        $display("R5 = %d",
            dut.datapath_inst.rf_inst.registers[5]);

        $display("");
        $display("RAM[100] = %d",
            dut.data_ram_inst.ram_array[100]);

        $display("RAM[105] = %d",
            dut.data_ram_inst.ram_array[105]);

        $display("================================");

        if (
            dut.datapath_inst.rf_inst.registers[1] == 32'd25 &&
            dut.datapath_inst.rf_inst.registers[5] == 32'd40 &&
            dut.data_ram_inst.ram_array[100] == 32'd77 &&
            dut.data_ram_inst.ram_array[105] == 32'd40
        ) begin
            $display("TEST PASSED!");
        end
        else begin
            $display("TEST FAILED!");
        end

        $display("CPU HALTED");
        $finish;

    end

    initial begin
        #2000;

        $display("ERROR: CPU TIMEOUT");
        $finish;
    end

endmodule
