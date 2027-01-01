`timescale 1ns / 1ps

module cache_tb;

    reg clk;
    reg rst;
    wire halted;

    integer forward_a_count;
    integer forward_b_count;
    integer cache_hit_count;
    integer cache_stall_count;

    pipelined_cpu dut (
        .clk(clk),
        .rst(rst),
        .halted(halted)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("system_cache.vcd");
        $dumpvars(0, cache_tb);

        clk = 1'b0;
        rst = 1'b1;

        forward_a_count = 0;
        forward_b_count = 0;
        cache_hit_count = 0;
        cache_stall_count = 0;

        #20 rst = 1'b0;

        $display("");
        $display("============================================================");
        $display("PIPELINED CPU + DIRECT MAPPED INSTRUCTION CACHE STARTED");
        $display("Variant 10: 4 lines, 2 words/line, ROM penalty = 7 cycles");
        $display("============================================================");

        wait (halted == 1'b1);
        #10;

        $display("");
        $display("====================== CPU RESULTS =========================");
        $display("R1  = %d", dut.rf_inst.registers[1]);
        $display("R2  = %d", dut.rf_inst.registers[2]);
        $display("R3  = %d", dut.rf_inst.registers[3]);
        $display("R4  = %d", dut.rf_inst.registers[4]);
        $display("R5  = %d", dut.rf_inst.registers[5]);
        $display("R6  = %d", dut.rf_inst.registers[6]);
        $display("R7  = %d", dut.rf_inst.registers[7]);
        $display("R8  = %d", dut.rf_inst.registers[8]);
        $display("R9  = %d", dut.rf_inst.registers[9]);
        $display("R10 = %d", dut.rf_inst.registers[10]);
        $display("");
        $display("RAM[100] = %d", dut.ram_inst.ram_array[100]);
        $display("RAM[105] = %d", dut.ram_inst.ram_array[105]);
        $display("");
        $display("Forward A events = %0d", forward_a_count);
        $display("Forward B events = %0d", forward_b_count);
        $display("Cache hit cycles = %0d", cache_hit_count);
        $display("Cache stall cycles = %0d", cache_stall_count);
        $display("============================================================");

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
            forward_b_count > 0 &&
            cache_hit_count > 0 &&
            cache_stall_count > 0
        ) begin
            $display("TEST PASSED!");
        end else begin
            $display("TEST FAILED!");
        end

        $display("PIPELINED CPU HALTED");
        $finish;
    end

    // Per-cycle status trace: hit is visible on sequential words fetched
    // from the same 2-word cache block; misses freeze the PC / IF-ID stage.
    always @(posedge clk) begin
        if (!rst && !halted) begin
            if (dut.icache_inst.hit)
                cache_hit_count = cache_hit_count + 1;
            if (dut.cache_stall)
                cache_stall_count = cache_stall_count + 1;
            if (dut.forward_a)
                forward_a_count = forward_a_count + 1;
            if (dut.forward_b)
                forward_b_count = forward_b_count + 1;

            $display(
                "TIME=%0t PC=%0d HIT=%b STALL=%b MEM_REQ=%b MEM_READY=%b IF=%h ID=%h EX=%h FA=%b FB=%b",
                $time,
                dut.pc_addr,
                dut.icache_inst.hit,
                dut.cache_stall,
                dut.cache_mem_req,
                dut.cache_mem_ready,
                dut.rom_instruction,
                dut.if_id_instr,
                dut.ex_instr,
                dut.forward_a,
                dut.forward_b
            );
        end
    end

    initial begin
        #20000;
        $display("ERROR: CPU TIMEOUT");
        $finish;
    end

endmodule
