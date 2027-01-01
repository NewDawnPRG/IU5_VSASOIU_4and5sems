`timescale 1ns / 1ps

module pipelined_cpu #(
    parameter DATA_WIDTH = 32,
    parameter PC_WIDTH = 10,
    parameter REG_ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,
    input wire [7:0] switches,
    output wire [7:0] leds,
    output wire halted
);

    localparam OP_STORE_RI  = 4'b0110;
    localparam OP_STORE_OFF = 4'b1000;

    // Instruction addresses remain 10-bit (PC_WIDTH).
    // The variant defines a separate 8-bit data/MMIO address space.
    localparam DATA_ADDR_WIDTH = 8;
    localparam RAM_ADDR_WIDTH  = 7;

    // ---------------------------------------------------------------------
    // Instruction fetch: PC -> Instruction Cache -> Slow ROM
    // ---------------------------------------------------------------------

    wire [PC_WIDTH-1:0] pc_addr;
    wire [DATA_WIDTH-1:0] rom_instruction;
    wire [DATA_WIDTH-1:0] ex_imm;

    wire pc_write;
    wire jump_en;

    wire cache_stall;
    wire stall;
    wire cache_mem_req;
    wire [PC_WIDTH-1:0] cache_mem_addr;
    wire [DATA_WIDTH-1:0] cache_mem_data0;
    wire [DATA_WIDTH-1:0] cache_mem_data1;
    wire cache_mem_ready;

    pc #(
        .ADDR_WIDTH(PC_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),
        .pc_write(pc_write),
        .jump_en(jump_en),
        .jump_addr(ex_imm[PC_WIDTH-1:0]),
        .pc_out(pc_addr)
    );

    instruction_cache #(
        .ADDR_WIDTH(PC_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .INDEX_BITS(2),
        .OFFSET_BITS(1)
    ) icache_inst (
        .clk(clk),
        .rst(rst),
        .cpu_addr(pc_addr),
        .cpu_data(rom_instruction),
        .cpu_stall(cache_stall),
        .mem_req(cache_mem_req),
        .mem_addr(cache_mem_addr),
        .mem_data0(cache_mem_data0),
        .mem_data1(cache_mem_data1),
        .mem_ready(cache_mem_ready)
    );

    slow_rom #(
        .ADDR_WIDTH(PC_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .MISS_PENALTY(7),
        .INIT_FILE("sim/program_lab8.bin")
    ) slow_rom_inst (
        .clk(clk),
        .rst(rst),
        .req(cache_mem_req),
        .addr(cache_mem_addr),
        .data0(cache_mem_data0),
        .data1(cache_mem_data1),
        .ready(cache_mem_ready)
    );

    // IF/ID is held during an instruction-cache miss.
    assign stall = cache_stall;

    wire [PC_WIDTH-1:0] if_id_pc;
    wire [DATA_WIDTH-1:0] if_id_instr;
    wire pipeline_flush;

    reg cache_stall_d;
    always @(posedge clk or posedge rst) begin
        if (rst)
            cache_stall_d <= 1'b0;
        else
            cache_stall_d <= cache_stall;
    end

    // Prevent the instruction already in ID from being executed twice
    // when an instruction-cache miss stalls the fetch stage.
    wire id_ex_flush;
    assign id_ex_flush = pipeline_flush || cache_stall_d;

    reg_if_id #(
        .INSTR_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(PC_WIDTH)
    ) if_id_inst (
        .clk(clk),
        .rst(rst),
        .stall(stall),
        .flush(pipeline_flush),
        .if_pc(pc_addr),
        .if_instr(rom_instruction),
        .id_pc(if_id_pc),
        .id_instr(if_id_instr)
    );

    // ---------------------------------------------------------------------
    // Decode
    // ---------------------------------------------------------------------

    wire [3:0] id_opcode;
    wire [REG_ADDR_WIDTH-1:0] id_rd;
    wire [REG_ADDR_WIDTH-1:0] id_rs1;
    wire [REG_ADDR_WIDTH-1:0] id_rs2;

    assign id_opcode = if_id_instr[31:28];
    assign id_rd     = if_id_instr[27:24];
    assign id_rs1    = if_id_instr[23:20];

    // For STORE, rd encodes the register that supplies the data to write.
    assign id_rs2 =
        ((id_opcode == OP_STORE_RI) || (id_opcode == OP_STORE_OFF))
        ? id_rd : if_id_instr[19:16];

    wire [DATA_WIDTH-1:0] id_imm;
    assign id_imm = {{16{if_id_instr[15]}}, if_id_instr[15:0]};

    wire [DATA_WIDTH-1:0] rf_data1;
    wire [DATA_WIDTH-1:0] rf_data2;

    wire ex_reg_write;
    wire [REG_ADDR_WIDTH-1:0] ex_rd;
    reg [DATA_WIDTH-1:0] ex_wb_data;

    register_file #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(REG_ADDR_WIDTH)
    ) rf_inst (
        .clk(clk),
        .rst(rst),
        .we(ex_reg_write),
        .read_addr1(id_rs1),
        .read_addr2(id_rs2),
        .write_addr(ex_rd),
        .write_data(ex_wb_data),
        .read_data1(rf_data1),
        .read_data2(rf_data2)
    );

    wire id_reg_write;
    wire id_mem_read;
    wire id_mem_write;
    wire id_alu_src_imm;
    wire [2:0] id_alu_ctrl;
    wire [1:0] id_wb_sel;
    wire id_is_jump;
    wire id_is_halt;

    pipeline_control control_inst (
        .opcode(id_opcode),
        .reg_write(id_reg_write),
        .mem_read(id_mem_read),
        .mem_write(id_mem_write),
        .alu_src_imm(id_alu_src_imm),
        .alu_ctrl(id_alu_ctrl),
        .wb_sel(id_wb_sel),
        .is_jump(id_is_jump),
        .is_halt(id_is_halt)
    );

    // ---------------------------------------------------------------------
    // ID/EX pipeline register
    // ---------------------------------------------------------------------

    wire [PC_WIDTH-1:0] ex_pc;
    wire [DATA_WIDTH-1:0] ex_instr;
    wire [REG_ADDR_WIDTH-1:0] ex_rs1;
    wire [REG_ADDR_WIDTH-1:0] ex_rs2;
    wire [DATA_WIDTH-1:0] ex_data1;
    wire [DATA_WIDTH-1:0] ex_data2;
    wire ex_mem_read;
    wire ex_mem_write;
    wire ex_alu_src_imm;
    wire [2:0] ex_alu_ctrl;
    wire [1:0] ex_wb_sel;
    wire ex_is_jump;
    wire ex_is_halt;

    reg_id_ex #(
        .DATA_WIDTH(DATA_WIDTH),
        .INSTR_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(PC_WIDTH),
        .REG_ADDR_WIDTH(REG_ADDR_WIDTH)
    ) id_ex_inst (
        .clk(clk),
        .rst(rst),
        .stall(1'b0),
        .flush(id_ex_flush),
        .id_pc(if_id_pc),
        .id_instr(if_id_instr),
        .id_rd(id_rd),
        .id_rs1(id_rs1),
        .id_rs2(id_rs2),
        .id_data1(rf_data1),
        .id_data2(rf_data2),
        .id_imm(id_imm),
        .id_reg_write(id_reg_write),
        .id_mem_read(id_mem_read),
        .id_mem_write(id_mem_write),
        .id_alu_src_imm(id_alu_src_imm),
        .id_alu_ctrl(id_alu_ctrl),
        .id_wb_sel(id_wb_sel),
        .id_is_jump(id_is_jump),
        .id_is_halt(id_is_halt),
        .ex_pc(ex_pc),
        .ex_instr(ex_instr),
        .ex_rd(ex_rd),
        .ex_rs1(ex_rs1),
        .ex_rs2(ex_rs2),
        .ex_data1(ex_data1),
        .ex_data2(ex_data2),
        .ex_imm(ex_imm),
        .ex_reg_write(ex_reg_write),
        .ex_mem_read(ex_mem_read),
        .ex_mem_write(ex_mem_write),
        .ex_alu_src_imm(ex_alu_src_imm),
        .ex_alu_ctrl(ex_alu_ctrl),
        .ex_wb_sel(ex_wb_sel),
        .ex_is_jump(ex_is_jump),
        .ex_is_halt(ex_is_halt)
    );

    // ---------------------------------------------------------------------
    // Forwarding and ALU
    // ---------------------------------------------------------------------

    wire forward_a;
    wire forward_b;

    reg [DATA_WIDTH-1:0] forward_data_reg;
    reg [REG_ADDR_WIDTH-1:0] forward_rd_reg;
    reg forward_we_reg;

    forwarding_unit #(
        .REG_ADDR_WIDTH(REG_ADDR_WIDTH)
    ) forwarding_inst (
        .ex_rs1(ex_rs1),
        .ex_rs2(ex_rs2),
        .prev_rd(forward_rd_reg),
        .prev_we(forward_we_reg),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            forward_data_reg <= {DATA_WIDTH{1'b0}};
            forward_rd_reg   <= {REG_ADDR_WIDTH{1'b0}};
            forward_we_reg   <= 1'b0;
        end else begin
            forward_data_reg <= ex_wb_data;
            forward_rd_reg   <= ex_rd;
            forward_we_reg   <= ex_reg_write && (ex_rd != 0);
        end
    end

    wire [DATA_WIDTH-1:0] ex_operand_a;
    wire [DATA_WIDTH-1:0] ex_operand_b_reg;
    wire [DATA_WIDTH-1:0] ex_operand_b;

    assign ex_operand_a = forward_a ? forward_data_reg : ex_data1;
    assign ex_operand_b_reg = forward_b ? forward_data_reg : ex_data2;
    assign ex_operand_b = ex_alu_src_imm ? ex_imm : ex_operand_b_reg;

    wire [DATA_WIDTH-1:0] ex_alu_result;
    wire flag_z;
    wire flag_c;

    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alu_inst (
        .a(ex_operand_a),
        .b(ex_operand_b),
        .alu_ctrl(ex_alu_ctrl),
        .result(ex_alu_result),
        .flag_z(flag_z),
        .flag_c(flag_c)
    );

    // ---------------------------------------------------------------------
    // Data memory + MMIO decoder + GPIO
    // ---------------------------------------------------------------------

    wire [DATA_ADDR_WIDTH-1:0] data_addr;
    wire [RAM_ADDR_WIDTH-1:0] ram_addr;

    wire [DATA_WIDTH-1:0] ram_data;
    wire [DATA_WIDTH-1:0] gpio_data;
    wire [DATA_WIDTH-1:0] data_read_value;

    wire we_ram;
    wire we_gpio;

    // The instruction address is 10-bit, but the specified data/MMIO map
    // is 8-bit. Only the low byte is presented to the data address decoder.
    assign data_addr = ex_alu_result[DATA_ADDR_WIDTH-1:0];
    assign ram_addr  = data_addr[RAM_ADDR_WIDTH-1:0];

    mmio_decoder #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(DATA_ADDR_WIDTH),
        .MMIO_BASE(8'h80)
    ) mmio_decoder_inst (
        .cpu_we(ex_mem_write),
        .cpu_addr(data_addr),
        .we_ram(we_ram),
        .we_gpio(we_gpio),
        .ram_data_out(ram_data),
        .gpio_data_out(gpio_data),
        .cpu_data_in(data_read_value)
    );

    data_ram #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(RAM_ADDR_WIDTH),
        .INIT_TEST_DATA(0)
    ) ram_inst (
        .clk(clk),
        .we(we_ram),
        .addr(ram_addr),
        .data_in(ex_operand_b_reg),
        .data_out(ram_data)
    );

    gpio_port #(
        .DATA_WIDTH(DATA_WIDTH)
    ) gpio_inst (
        .clk(clk),
        .rst(rst),
        .we(we_gpio),
        .data_in(ex_operand_b_reg),
        .data_out(gpio_data),
        .switches(switches),
        .leds(leds)
    );

    // ---------------------------------------------------------------------
    // Write-back
    // ---------------------------------------------------------------------

    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_IMM = 2'b10;

    always @(*) begin
        case (ex_wb_sel)
            WB_ALU: ex_wb_data = ex_alu_result;
            WB_MEM: ex_wb_data = data_read_value;
            WB_IMM: ex_wb_data = ex_imm;
            default: ex_wb_data = {DATA_WIDTH{1'b0}};
        endcase
    end

    // ---------------------------------------------------------------------
    // Halt / control flow
    // ---------------------------------------------------------------------

    reg halted_reg;
    assign halted = halted_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            halted_reg <= 1'b0;
        else if (ex_is_halt)
            halted_reg <= 1'b1;
    end

    assign pipeline_flush = ex_is_jump || ex_is_halt || halted_reg;
    assign jump_en = ex_is_jump;

    // A jump in EX has priority over an outstanding instruction fetch miss.
    assign pc_write = !halted_reg && !ex_is_halt &&
                      (ex_is_jump || !cache_stall);

endmodule
