`timescale 1ns / 1ps

module soc_tb;

    reg clk;
    reg rst;
    reg [7:0] external_switches;

    wire [7:0] external_leds;
    wire halted;

    microcontroller_top dut (
        .clk(clk),
        .rst(rst),
        .switches(external_switches),
        .leds(external_leds),
        .halted(halted)
    );

    always #5 clk = ~clk;

    always @(external_leds) begin
        if (!rst)
            $display("TIME=%0t: LEDs = 0x%02h (%08b)",
                     $time, external_leds, external_leds);
    end

    initial begin
        $dumpfile("soc.vcd");
        $dumpvars(0, soc_tb);

        clk = 1'b0;
        rst = 1'b1;
        external_switches = 8'h00;

        #25 rst = 1'b0;
        $display("\n========================================");
        $display("SoC STARTED: MMIO GPIO test, base = 0x80");
        $display("========================================\n");

        // The firmware continuously performs LOAD GPIO -> STORE GPIO.
        // Give the instruction cache and pipeline time to start.
        #250;
        external_switches = 8'hF0;
        $display("TIME=%0t: switches changed to 0xF0", $time);

        wait (external_leds == 8'hF0);
        $display("PASS: LEDs received 0xF0");

        // Address 0x80 must go to GPIO, not RAM[0].
        if (dut.cpu_inst.ram_inst.ram_array[0] !== 32'd0) begin
            $display("FAIL: MMIO write corrupted RAM[0]");
            $finish;
        end

        #100;
        external_switches = 8'h3C;
        $display("TIME=%0t: switches changed to 0x3C", $time);

        wait (external_leds == 8'h3C);
        $display("PASS: LEDs received 0x3C");

        if (dut.cpu_inst.ram_inst.ram_array[0] !== 32'd0) begin
            $display("FAIL: MMIO write corrupted RAM[0]");
            $finish;
        end else begin
            $display("PASS: RAM[0] was not modified by GPIO writes");
        end

        #50;
        $display("\n========================================");
        $display("MMIO GPIO TEST PASSED");
        $display("========================================");
        $finish;
    end

    initial begin
        #3000;
        $display("ERROR: simulation timeout, LEDs=%02h switches=%02h",
                 external_leds, external_switches);
        $finish;
    end

endmodule
