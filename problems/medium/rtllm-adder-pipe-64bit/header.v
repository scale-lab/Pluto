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