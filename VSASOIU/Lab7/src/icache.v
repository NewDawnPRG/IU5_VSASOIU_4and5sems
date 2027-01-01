`timescale 1ns / 1ps

// Instruction cache: direct-mapped, 4 lines, 2 instructions per line.
// Address is word-addressed: [TAG | INDEX(2) | OFFSET(1)].
module instruction_cache #(
    parameter ADDR_WIDTH  = 10,
    parameter DATA_WIDTH  = 32,
    parameter INDEX_BITS  = 2,
    parameter OFFSET_BITS = 1
)(
    input  wire                  clk,
    input  wire                  rst,

    // CPU side
    input  wire [ADDR_WIDTH-1:0] cpu_addr,
    output wire [DATA_WIDTH-1:0] cpu_data,
    output wire                  cpu_stall,

    // Slow memory side
    output wire                  mem_req,
    output wire [ADDR_WIDTH-1:0] mem_addr,
    input  wire [DATA_WIDTH-1:0] mem_data0,
    input  wire [DATA_WIDTH-1:0] mem_data1,
    input  wire                  mem_ready
);

    localparam TAG_BITS   = ADDR_WIDTH - INDEX_BITS - OFFSET_BITS;
    localparam CACHE_DEPTH = (1 << INDEX_BITS);

    reg [DATA_WIDTH-1:0] cache_word0 [0:CACHE_DEPTH-1];
    reg [DATA_WIDTH-1:0] cache_word1 [0:CACHE_DEPTH-1];
    reg [TAG_BITS-1:0]   cache_tag   [0:CACHE_DEPTH-1];
    reg                  cache_valid [0:CACHE_DEPTH-1];

    wire [INDEX_BITS-1:0] cpu_index;
    wire [TAG_BITS-1:0]   cpu_tag;
    wire                  cpu_offset;
    wire                  hit;

    assign cpu_index  = cpu_addr[OFFSET_BITS + INDEX_BITS - 1 : OFFSET_BITS];
    assign cpu_tag    = cpu_addr[ADDR_WIDTH - 1 : OFFSET_BITS + INDEX_BITS];
    assign cpu_offset = cpu_addr[0];

    assign hit = cache_valid[cpu_index] &&
                 (cache_tag[cpu_index] == cpu_tag);

    assign cpu_stall = !hit;

    assign cpu_data = !hit ? {DATA_WIDTH{1'b0}} :
                      (cpu_offset ? cache_word1[cpu_index]
                                  : cache_word0[cpu_index]);

    // Main memory always receives the aligned base address of a 2-word block.
    assign mem_addr = {cpu_addr[ADDR_WIDTH-1:OFFSET_BITS],
                       {OFFSET_BITS{1'b0}}};

    // One request is issued per miss. The requested address is latched so that
    // a later PC redirect cannot corrupt the cache line being filled.
    reg                  miss_active;
    reg [ADDR_WIDTH-1:0] miss_addr;

    assign mem_req = !hit && !miss_active;

    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            miss_active <= 1'b0;
            miss_addr   <= {ADDR_WIDTH{1'b0}};
            for (i = 0; i < CACHE_DEPTH; i = i + 1) begin
                cache_valid[i] <= 1'b0;
                cache_tag[i]   <= {TAG_BITS{1'b0}};
                cache_word0[i] <= {DATA_WIDTH{1'b0}};
                cache_word1[i] <= {DATA_WIDTH{1'b0}};
            end
        end else begin
            if (!miss_active && !hit) begin
                miss_active <= 1'b1;
                miss_addr <= {cpu_addr[ADDR_WIDTH-1:OFFSET_BITS],
                              {OFFSET_BITS{1'b0}}};
            end

            if (miss_active && mem_ready) begin
                cache_word0[miss_addr[OFFSET_BITS + INDEX_BITS - 1 : OFFSET_BITS]] <= mem_data0;
                cache_word1[miss_addr[OFFSET_BITS + INDEX_BITS - 1 : OFFSET_BITS]] <= mem_data1;
                cache_tag[miss_addr[OFFSET_BITS + INDEX_BITS - 1 : OFFSET_BITS]] <=
                    miss_addr[ADDR_WIDTH - 1 : OFFSET_BITS + INDEX_BITS];
                cache_valid[miss_addr[OFFSET_BITS + INDEX_BITS - 1 : OFFSET_BITS]] <= 1'b1;
                miss_active <= 1'b0;
            end
        end
    end

endmodule
