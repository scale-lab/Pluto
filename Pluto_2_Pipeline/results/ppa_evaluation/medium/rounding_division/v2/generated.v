module div_by_pow2_round_up_saturate #(
    parameter DIV_LOG2 = 3,
    parameter OUT_WIDTH = 32,
    parameter IN_WIDTH = OUT_WIDTH + DIV_LOG2
) (
    input  wire [IN_WIDTH-1:0] din,
    output wire [OUT_WIDTH-1:0] dout
);

    // Extract bits for rounding
    wire [OUT_WIDTH-1:0] quotient = din[IN_WIDTH-1:DIV_LOG2];
    wire round_bit = din[DIV_LOG2-1];

    // Add rounding bit
    wire [OUT_WIDTH:0] rounded = {1'b0, quotient} + round_bit;

    // Saturate at max value
    assign dout = (rounded[OUT_WIDTH] == 1'b1) ? {OUT_WIDTH{1'b1}} : rounded[OUT_WIDTH-1:0];

endmodule
