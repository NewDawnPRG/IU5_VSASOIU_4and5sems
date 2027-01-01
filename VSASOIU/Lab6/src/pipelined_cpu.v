`timescale 1ns / 1ps

module pipelined_cpu #(
    parameter DATA_WIDTH = 32,
    parameter PC_WIDTH = 10,
    parameter REG_ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,
    output wire halted
);

    localparam OP_STORE_RI  = 4'b0110;
    localparam OP_STORE_OFF = 4'b1000;

    wire [PC_WIDTH-1:0] pc_addr;
    wire [DATA_WIDTH-1:0] rom_instruction;

    wire pc_write;
    wire jump_en;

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

    instruction_rom #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(PC_WIDTH)
    ) rom_inst (
        .addr(pc_addr),
        .instruction(rom_instruction)
    );

    wire [PC_WIDTH-1:0] if_id_pc;
    wire [DATA_WIDTH-1:0] if_id_instr;

    wire stall;
    wire pipeline_flush;

    assign stall = 1'b0;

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

    wire [3:0] id_opcode;
    wire [REG_ADDR_WIDTH-1:0] id_rd;
    wire [REG_ADDR_WIDTH-1:0] id_rs1;
    wire [REG_ADDR_WIDTH-1:0] id_rs2;

    assign id_opcode = if_id_instr[31:28];

    assign id_rd = if_id_instr[27:24];
    assign id_rs1 = if_id_instr[23:20];

    assign id_rs2 =
        ((id_opcode == OP_STORE_RI) ||
         (id_opcode == OP_STORE_OFF))
        ? id_rd : if_id_instr[19:16];

    wire [DATA_WIDTH-1:0] id_imm;

    assign id_imm = {
        {16{if_id_instr[15]}},
        if_id_instr[15:0]
    };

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

    wire [PC_WIDTH-1:0] ex_pc;
    wire [DATA_WIDTH-1:0] ex_instr;

    wire [REG_ADDR_WIDTH-1:0] ex_rs1;
    wire [REG_ADDR_WIDTH-1:0] ex_rs2;

    wire [DATA_WIDTH-1:0] ex_data1;
    wire [DATA_WIDTH-1:0] ex_data2;
    wire [DATA_WIDTH-1:0] ex_imm;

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

        .stall(stall),
        .flush(pipeline_flush),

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

    always @(posedge clk) begin

        if (rst) begin

            forward_data_reg <= 0;
            forward_rd_reg <= 0;
            forward_we_reg <= 0;

        end

        else begin

            forward_data_reg <= ex_wb_data;
            forward_rd_reg <= ex_rd;

            forward_we_reg <= ex_reg_write &&
                              (ex_rd != 0);

        end

    end

    wire [DATA_WIDTH-1:0] ex_operand_a;
    wire [DATA_WIDTH-1:0] ex_operand_b_reg;
    wire [DATA_WIDTH-1:0] ex_operand_b;

    assign ex_operand_a =
        forward_a ? forward_data_reg : ex_data1;

    assign ex_operand_b_reg =
        forward_b ? forward_data_reg : ex_data2;

    assign ex_operand_b =
        ex_alu_src_imm ? ex_imm : ex_operand_b_reg;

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

    wire [PC_WIDTH-1:0] ram_addr;
    wire [DATA_WIDTH-1:0] ram_data;

    assign ram_addr = ex_alu_result[PC_WIDTH-1:0];

    data_ram #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(PC_WIDTH),
        .INIT_TEST_DATA(1)
    ) ram_inst (
        .clk(clk),

        .we(ex_mem_write),

        .addr(ram_addr),

        .data_in(ex_operand_b_reg),
        .data_out(ram_data)
    );

    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_IMM = 2'b10;

    always @(*) begin

        case (ex_wb_sel)

            WB_ALU:
                ex_wb_data = ex_alu_result;

            WB_MEM:
                ex_wb_data = ram_data;

            WB_IMM:
                ex_wb_data = ex_imm;

            default:
                ex_wb_data = 0;

        endcase

    end

    reg halted_reg;

    assign halted = halted_reg;

    always @(posedge clk) begin

        if (rst)
            halted_reg <= 1'b0;

        else if (ex_is_halt)
            halted_reg <= 1'b1;

    end

    assign pipeline_flush =
        ex_is_jump || ex_is_halt || halted_reg;

    assign jump_en = ex_is_jump;

    assign pc_write =
        !halted_reg && !ex_is_halt;

endmodule
