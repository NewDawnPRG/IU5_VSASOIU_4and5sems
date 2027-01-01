`timescale 1ns / 1ps

module datapath_tb;

    parameter DATA_WIDTH = 32;
    parameter ADDR_WIDTH = 4;

    reg clk, rst, we;
    reg [ADDR_WIDTH-1:0] read_addr1, read_addr2, write_addr;
    reg [2:0] alu_ctrl;
    wire [DATA_WIDTH-1:0] alu_result_out;
    wire flag_z, flag_c;

    datapath #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .clk(clk), .rst(rst), .we(we),
        .read_addr1(read_addr1), .read_addr2(read_addr2),
        .write_addr(write_addr),
        .alu_ctrl(alu_ctrl),
        .alu_result_out(alu_result_out),
        .flag_z(flag_z),
        .flag_c(flag_c)
    );

    always #5 clk = ~clk;

    integer errors = 0;

    task check_alu;
        input [2:0]            ctrl;
        input [DATA_WIDTH-1:0] A, B;
        input [DATA_WIDTH-1:0] exp_res;
        input                  exp_z, exp_c;
        begin
            we = 0;
            dut.rf_inst.registers[1] = A;
            dut.rf_inst.registers[2] = B;
            read_addr1 = 1;
            read_addr2 = 2;
            alu_ctrl   = ctrl;
            #1;
            if (alu_result_out !== exp_res ||
                flag_z         !== exp_z   ||
                flag_c         !== exp_c) begin
                $display("FAIL ctrl=%b A=%h B=%h -> res=%h (exp %h) Z=%b (exp %b) C=%b (exp %b)",
                         ctrl, A, B, alu_result_out, exp_res,
                         flag_z, exp_z, flag_c, exp_c);
                errors = errors + 1;
            end else
                $display("OK   ctrl=%b A=%h B=%h -> res=%h Z=%b C=%b",
                         ctrl, A, B, alu_result_out, flag_z, flag_c);
        end
    endtask

    task do_op_to_reg;
        input [ADDR_WIDTH-1:0] ra, rb, rw;
        input [2:0]            ctrl;
        begin
            read_addr1 = ra;
            read_addr2 = rb;
            alu_ctrl   = ctrl;
            write_addr = rw;
            we         = 1;
            @(posedge clk);
            #1;
            we = 0;
            #1;
        end
    endtask

    initial begin
        $dumpfile("datapath.vcd");
        $dumpvars(0, datapath_tb);

        clk = 0; rst = 1; we = 0;
        read_addr1 = 0; read_addr2 = 0; write_addr = 0; alu_ctrl = 0;

        #12 rst = 0;
        #5;

        $display("=== ALU combinational tests ===");

        check_alu(3'b000, 32'd10,         32'd5, 32'd15,       0, 0);
        check_alu(3'b000, 32'hFFFFFFFF,   32'd1, 32'h0,        1, 1);
        check_alu(3'b000, 32'h7FFFFFFF,   32'd1, 32'h80000000, 0, 0);

        check_alu(3'b001, 32'd10, 32'd5,  32'd5,        0, 0);
        check_alu(3'b001, 32'd5,  32'd10, 32'hFFFFFFFB, 0, 1);
        check_alu(3'b001, 32'd10, 32'd10, 32'd0,        1, 0);

        check_alu(3'b110, 32'd10, 32'd5,  32'hFFFFFFFB, 0, 1);
        check_alu(3'b110, 32'd5,  32'd10, 32'd5,        0, 0);
        check_alu(3'b110, 32'd10, 32'd10, 32'd0,        1, 0);

        check_alu(3'b010, 32'hFF00FF00, 32'h0F0F0F0F, 32'h0F000F00, 0, 0);
        check_alu(3'b010, 32'hFFFFFFFF, 32'hAAAAAAAA, 32'hAAAAAAAA, 0, 0);

        check_alu(3'b011, 32'hFF00FF00, 32'h0F0F0F0F, 32'hFF0FFF0F, 0, 0);
        check_alu(3'b011, 32'h0,        32'h0,        32'h0,        1, 0);

        check_alu(3'b100, 32'h0,        32'h0, 32'hFFFFFFFF, 0, 0);
        check_alu(3'b100, 32'hAAAAAAAA, 32'h0, 32'h55555555, 0, 0);
        check_alu(3'b100, 32'hFFFFFFFF, 32'h0, 32'h0,        1, 0);

        check_alu(3'b101, 32'd3, 32'd5, 32'd1, 0, 0);
        check_alu(3'b101, 32'd5, 32'd3, 32'd0, 1, 0);
        check_alu(3'b101, 32'd5, 32'd5, 32'd0, 1, 0);

        $display("=== Datapath integration tests ===");

        dut.rf_inst.registers[1] = 32'd100;
        dut.rf_inst.registers[2] = 32'd25;

        do_op_to_reg(1, 2, 3, 3'b000);
        if (dut.rf_inst.registers[3] !== 32'd125) begin
            $display("FAIL R3=R1+R2 -> %0d", dut.rf_inst.registers[3]);
            errors = errors + 1;
        end else
            $display("OK   R3 = R1+R2 = %0d", dut.rf_inst.registers[3]);

        do_op_to_reg(1, 2, 4, 3'b001);
        if (dut.rf_inst.registers[4] !== 32'd75) begin
            $display("FAIL R4=R1-R2 -> %0d", dut.rf_inst.registers[4]);
            errors = errors + 1;
        end else
            $display("OK   R4 = R1-R2 = %0d", dut.rf_inst.registers[4]);

        do_op_to_reg(1, 0, 5, 3'b100);
        if (dut.rf_inst.registers[5] !== ~32'd100) begin
            $display("FAIL R5=~R1");
            errors = errors + 1;
        end else
            $display("OK   R5 = ~R1 = %h", dut.rf_inst.registers[5]);

        do_op_to_reg(2, 1, 6, 3'b101);
        if (dut.rf_inst.registers[6] !== 32'd1) begin
            $display("FAIL R6=CMP(R2,R1)");
            errors = errors + 1;
        end else
            $display("OK   R6 = CMP(R2,R1) = %0d", dut.rf_inst.registers[6]);

        do_op_to_reg(1, 1, 7, 3'b001);
        if (dut.rf_inst.registers[7] !== 32'd0 || flag_z !== 1'b1) begin
            $display("FAIL R7=R1-R1 Z=1");
            errors = errors + 1;
        end else
            $display("OK   R7 = R1-R1 = 0, Z=1");

        do_op_to_reg(1, 2, 0, 3'b000);
        read_addr1 = 0;
        read_addr2 = 0;
        #1;
        if (alu_result_out !== 32'd0) begin
            $display("FAIL R0 not zero");
            errors = errors + 1;
        end else
            $display("OK   R0 hardwired-zero preserved");

        if (errors == 0)
            $display("===== ALL TESTS PASSED =====");
        else
            $display("===== %0d TEST(S) FAILED =====", errors);

        #50 $finish;
    end

endmodule
