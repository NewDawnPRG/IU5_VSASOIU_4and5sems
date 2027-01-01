`timescale 1ns / 1ps

module pipeline_tb;

    reg clk;
    reg rst;

    wire halted;

    integer forward_a_count;
    integer forward_b_count;

    pipelined_cpu dut (
        .clk(clk),
        .rst(rst),
        .halted(halted)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin

        if (!rst && !halted) begin

            $display(
                "TIME=%0t PC=%0d IF=%h ID=%h EX=%h FA=%b FB=%b STALL=%b",
                $time,
                dut.pc_addr,
                dut.rom_instruction,
                dut.if_id_instr,
                dut.ex_instr,
                dut.forward_a,
                dut.forward_b,
                dut.stall
            );

            if (dut.forward_a)
                forward_a_count = forward_a_count + 1;

            if (dut.forward_b)
                forward_b_count = forward_b_count + 1;

        end

    end

    initial begin

        $dumpfile("pipeline.vcd");
        $dumpvars(0, pipeline_tb);

        clk = 0;
        rst = 1;

        forward_a_count = 0;
        forward_b_count = 0;

        #20 rst = 0;

        $display("");
        $display("==================================");
        $display("PIPELINED CPU STARTED");
        $display("==================================");

        wait (halted == 1'b1);

        #10;

        $display("");
        $display("========== CPU RESULTS ==========");

        $display("R1  = %d",
            dut.rf_inst.registers[1]);

        $display("R2  = %d",
            dut.rf_inst.registers[2]);

        $display("R3  = %d",
            dut.rf_inst.registers[3]);

        $display("R4  = %d",
            dut.rf_inst.registers[4]);

        $display("R5  = %d",
            dut.rf_inst.registers[5]);

        $display("R6  = %d",
            dut.rf_inst.registers[6]);

        $display("R7  = %d",
            dut.rf_inst.registers[7]);

        $display("R8  = %d",
            dut.rf_inst.registers[8]);

        $display("R9  = %d",
            dut.rf_inst.registers[9]);

        $display("R10 = %d",
            dut.rf_inst.registers[10]);

        $display("");
        $display("RAM[100] = %d",
            dut.ram_inst.ram_array[100]);

        $display("RAM[105] = %d",
            dut.ram_inst.ram_array[105]);

        $display("");
        $display("Forward A events = %d", forward_a_count);
        $display("Forward B events = %d", forward_b_count);

        $display("==================================");

        if (
            dut.rf_inst.registers[1]  === 32'd10 &&
            dut.rf_inst.registers[2]  === 32'd20 &&
            dut.rf_inst.registers[3]  === 32'd10 &&
            dut.rf_inst.registers[4]  === 32'd10 &&
            dut.rf_inst.registers[5]  === 32'd100 &&
            dut.rf_inst.registers[6]  === 32'd25 &&
            dut.rf_inst.registers[7]  === 32'd35 &&
            dut.rf_inst.registers[8]  === 32'd77 &&
            dut.rf_inst.registers[9]  === 32'd40 &&
            dut.rf_inst.registers[10] === 32'd75 &&

            dut.ram_inst.ram_array[100] === 32'd77 &&
            dut.ram_inst.ram_array[105] === 32'd75 &&

            forward_a_count > 0 &&
            forward_b_count > 0
        ) begin

            $display("TEST PASSED!");

        end

        else begin

            $display("TEST FAILED!");

        end

        $display("PIPELINED CPU HALTED");

        $finish;

    end

    initial begin

        #2000;

        $display("ERROR: CPU TIMEOUT");

        $finish;

    end

endmodule
