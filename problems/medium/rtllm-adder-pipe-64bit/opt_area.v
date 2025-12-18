// -----------------------------------------------------------------------------
// adder_pipe_64bit — Area-optimized 2-stage pipelined 64-bit ripple adder
//
// • Stages: 2 (lower 32 bits, then upper 32 bits + carry)
// • Latency: 2 cycles from i_en to o_en
// • Throughput: up to 1 result/cycle for continuous i_en
// • Area focus: ripple adders + minimal pipeline registers
// -----------------------------------------------------------------------------
module opt_model #(
    parameter DATA_WIDTH = 64
)(
    input                   clk,
    input                   rst_n,   // active-low reset
    input                   i_en,    // input enable (valid operands this cycle)
    input  [DATA_WIDTH-1:0] adda,
    input  [DATA_WIDTH-1:0] addb,
    output [DATA_WIDTH:0]   result,  // 65-bit sum
    output                  o_en     // output valid
);

    // -----------------------------
    // Slice operands into 2x32-bit
    // -----------------------------
    wire [31:0] a_lo = adda[31:0];
    wire [31:0] a_hi = adda[63:32];
    wire [31:0] b_lo = addb[31:0];
    wire [31:0] b_hi = addb[63:32];


    reg [1:0] en_pipe;
    assign o_en = en_pipe[1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            en_pipe <= 2'b00;
        else
            en_pipe <= {en_pipe[0], i_en};
    end

 
    reg        c_lo;          // carry out of low 32-bit add
    reg [31:0] s_lo;          // sum of low 32-bit add

    // pipeline copies for Stage 1 consumption (1-cycle delay)
    reg [31:0] s_lo_d1;       // align low sum to Stage 1 output
    reg [31:0] a_hi_d1;       // align high operands to Stage 1
    reg [31:0] b_hi_d1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {c_lo, s_lo} <= 33'd0;
            s_lo_d1      <= 32'd0;
            a_hi_d1      <= 32'd0;
            b_hi_d1      <= 32'd0;
        end else begin
            // Only do work and load hi-slice pipes when a new op arrives
            if (i_en) begin
                {c_lo, s_lo} <= a_lo + b_lo; // ripple add (area-minimal)
                a_hi_d1      <= a_hi;
                b_hi_d1      <= b_hi;
            end
            // 1-cycle delay for the low sum to line up with final output
            s_lo_d1 <= s_lo;
        end
    end


    reg        c_hi;          // final carry out (bit 64)
    reg [31:0] s_hi;          // sum of high 32-bit add

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {c_hi, s_hi} <= 33'd0;
        end else begin
            if (en_pipe[0]) begin
                {c_hi, s_hi} <= a_hi_d1 + b_hi_d1 + c_lo; // ripple add
            end
        end
    end

    // ------------------------
    // Output assembly (aligned)
    // ------------------------
    assign result = {c_hi, s_hi, s_lo_d1};

endmodule
