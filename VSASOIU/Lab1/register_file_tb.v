`timescale 1ns / 1ps

module register_file_tb;

    parameter DATA_WIDTH = 32;
    parameter ADDR_WIDTH = 4;
    localparam N = (1 << ADDR_WIDTH);

    reg clk, rst, we;
    reg [ADDR_WIDTH-1:0] read_addr1, read_addr2, write_addr;
    reg [DATA_WIDTH-1:0] write_data;
    wire [DATA_WIDTH-1:0] read_data1, read_data2;

    register_file #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .clk(clk), .rst(rst), .we(we),
        .read_addr1(read_addr1), .read_addr2(read_addr2), .write_addr(write_addr),
        .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    always #5 clk = ~clk;

    integer i, errors;
    integer rand_addr;

    task check;
        input [ADDR_WIDTH-1:0] addr;
        input [DATA_WIDTH-1:0] expected;
        input [255:0] msg;
        begin
            read_addr1 = addr;
            #1;
            if (read_data1 !== expected) begin
                $display("FAIL [%0s]: addr=%0d expected=%h got=%h",
                         msg, addr, expected, read_data1);
                errors = errors + 1;
            end else
                $display("OK   [%0s]: addr=%0d value=%h", msg, addr, read_data1);
        end
    endtask

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, register_file_tb);

        errors = 0;
        clk = 0; rst = 1; we = 0;
        read_addr1 = 0; read_addr2 = 0; write_addr = 0; write_data = 0;

        // ---------- 1. ПРОВЕРКА АСИНХРОННОГО СБРОСА ----------
        #3;
        if (dut.registers[1] !== 0 || dut.registers[15] !== 0) begin
            $display("FAIL: asynchronous reset did not clear registers");
            errors = errors + 1;
        end else
            $display("OK: asynchronous reset cleared registers before any clk edge");

        @(negedge clk);
        rst = 0;

        // ---------- 2. ЗАПИСЬ ВО ВСЕ РЕГИСТРЫ (кроме R0) ----------
        for (i = 1; i < N; i = i + 1) begin
            @(negedge clk);
            we = 1;
            write_addr = i[ADDR_WIDTH-1:0];
            write_data = 32'hA000_0000 + i;
        end
        @(negedge clk);
        we = 0;

        // ---------- 3. ЧТЕНИЕ ВСЕХ РЕГИСТРОВ ----------
        for (i = 1; i < N; i = i + 1)
            check(i[ADDR_WIDTH-1:0], 32'hA000_0000 + i, "read-after-write");

        // ---------- 4. HARDWIRED ZERO: ПОПЫТКА ЗАПИСИ В R0 ----------
        @(negedge clk);
        we = 1; write_addr = 0; write_data = 32'hDEAD_BEEF;
        @(negedge clk);
        we = 0;
        check(0, 32'h0, "R0 hardwired-zero on write");
        read_addr2 = 0; #1;
        if (read_data2 !== 0) begin
            $display("FAIL: R0 read port2 = %h", read_data2);
            errors = errors + 1;
        end

        // ---------- 5. ЗАПИСЬ (порт A) НЕ МЕШАЕТ ЧТЕНИЮ (порты B, C) ----------
        @(negedge clk);
        we = 1; write_addr = 10; write_data = 32'hBEEF_0000;
        read_addr1 = 1; read_addr2 = 2;
        #1;
        if (read_data1 !== 32'hA000_0001 || read_data2 !== 32'hA000_0002) begin
            $display("FAIL: simultaneous read/write interference r1=%h r2=%h",
                     read_data1, read_data2);
            errors = errors + 1;
        end else
            $display("OK: write to R10 did not disturb reads from R1/R2");
        @(negedge clk); we = 0;

        // ---------- 6. ЧТЕНИЕ И ЗАПИСЬ ПО ОДНОМУ АДРЕСУ В ОДНОМ ТАКТЕ ----------
        @(negedge clk);
        we = 1; write_addr = 11; write_data = 32'hCAFE_0000;
        read_addr1 = 11;
        #1;
        $display("same-cycle R/W: BEFORE edge  read_data1 = %h (old)", read_data1);
        @(posedge clk); #1;
        $display("same-cycle R/W: AFTER  edge  read_data1 = %h (new)", read_data1);
        we = 0;

        // ---------- 7. ПОВТОРНЫЙ СБРОС ПОСРЕДИ РАБОТЫ ----------
        @(negedge clk); rst = 1;
        #1;
        if (dut.registers[5] !== 0 || dut.registers[15] !== 0) begin
            $display("FAIL: mid-run reset");
            errors = errors + 1;
        end else
            $display("OK: mid-run asynchronous reset");
        @(negedge clk); rst = 0;

        // ---------- 8. СЛУЧАЙНЫЕ ЧТЕНИЯ ----------
        for (i = 0; i < 6; i = i + 1) begin
            rand_addr = $unsigned($random) % N;
            read_addr1 = rand_addr[ADDR_WIDTH-1:0];
            #1;
            $display("random read: addr=%0d -> %h", rand_addr, read_data1);
        end

        // ---------- 9. ИТОГ ----------
        if (errors == 0)
            $display("===== ALL TESTS PASSED =====");
        else
            $display("===== %0d TEST(S) FAILED =====", errors);

        #50 $finish;
    end

endmodule
