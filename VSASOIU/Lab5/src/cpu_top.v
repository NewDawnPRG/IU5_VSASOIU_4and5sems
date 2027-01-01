`timescale 1ns / 1ps

module cpu_top #(
    parameter DATA_WIDTH = 32,
    parameter MEM_ADDR_WIDTH = 10,
    parameter REG_ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst
);

    localparam OP_STORE_RI  = 4'b0110;
    localparam OP_STORE_OFF = 4'b1000;

    wire [MEM_ADDR_WIDTH-1:0] pc_addr;

    wire pc_write;
    wire jump_en;

    wire [DATA_WIDTH-1:0] rom_instruction;

    reg [DATA_WIDTH-1:0] instruction_reg;

    wire ir_write;

    wire [3:0] opcode;

    assign opcode = instruction_reg[31:28];

    wire [3:0] rd;
    wire [3:0] rs1;
    wire [3:0] rs2;

    assign rd  = instruction_reg[27:24];
    assign rs1 = instruction_reg[23:20];
    assign rs2 = instruction_reg[19:16];

    wire [3:0] rf_read_addr2;

    assign rf_read_addr2 =
        ((opcode == OP_STORE_RI) || (opcode == OP_STORE_OFF))
        ? rd : rs2;

    wire [DATA_WIDTH-1:0] immediate;

    assign immediate = {
        {16{instruction_reg[15]}},
        instruction_reg[15:0]
    };

    wire we_rf;
    wire [2:0] alu_ctrl;

    wire mem_we;
    wire alu_src_imm;
    wire [1:0] wb_sel;

    wire halted;


    wire [DATA_WIDTH-1:0] alu_result;
    wire [DATA_WIDTH-1:0] store_data;

    wire flag_z;
    wire flag_c;

    wire [DATA_WIDTH-1:0] ram_data_out;

    wire [MEM_ADDR_WIDTH-1:0] ram_addr;

    assign ram_addr = alu_result[MEM_ADDR_WIDTH-1:0];

    pc #(
        .ADDR_WIDTH(MEM_ADDR_WIDTH)
    ) pc_inst (
        .clk(clk),
        .rst(rst),

        .pc_write(pc_write),
        .jump_en(jump_en),
        .jump_addr(instruction_reg[9:0]),

        .pc_out(pc_addr)
    );

    instruction_rom #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(MEM_ADDR_WIDTH)
    ) rom_inst (
        .addr(pc_addr),
        .instruction(rom_instruction)
    );

    always @(posedge clk or posedge rst) begin

        if (rst)
            instruction_reg <= {DATA_WIDTH{1'b0}};

        else if (ir_write)
            instruction_reg <= rom_instruction;

    end

    control_unit #(
        .OPCODE_WIDTH(4)
    ) cu_inst (
        .clk(clk),
        .rst(rst),

        .opcode(opcode),

        .we_rf(we_rf),
        .alu_ctrl(alu_ctrl),

        .mem_we(mem_we),
        .alu_src_imm(alu_src_imm),
        .wb_sel(wb_sel),

        .pc_write(pc_write),
        .jump_en(jump_en),

        .unused_addr(),

        .ir_write(ir_write),
        .halted(halted)
    );

    datapath #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(REG_ADDR_WIDTH)
    ) datapath_inst (
        .clk(clk),
        .rst(rst),

        .we_rf(we_rf),

        .read_addr1(rs1),
        .read_addr2(rf_read_addr2),
        .write_addr(rd),

        .alu_ctrl(alu_ctrl),
        .alu_src_imm(alu_src_imm),

        .imm_data(immediate),
        .mem_data(ram_data_out),

        .wb_sel(wb_sel),

        .alu_result_out(alu_result),
        .store_data_out(store_data),

        .flag_z(flag_z),
        .flag_c(flag_c)
    );

    data_ram #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(MEM_ADDR_WIDTH),
        .INIT_TEST_DATA(1)
    ) data_ram_inst (
        .clk(clk),
        .we(mem_we),

        .addr(ram_addr),

        .data_in(store_data),
        .data_out(ram_data_out)
    );

endmodule
