module quadratic_poly #(
    parameter int W = 16
) (
    input  logic signed [W-1:0] x,
    input  logic signed [W-1:0] a2,
    input  logic signed [W-1:0] a1,
    input  logic signed [W-1:0] a0,
    output logic signed [2*W:0] y
);

    // Intermediate signals
    logic signed [2*W-1:0] x_sq;
    logic signed [2*W:0] a2_x_sq;
    logic signed [2*W:0] a1_x;
    logic signed [2*W:0] a0_ext;

    // Compute x squared (width 2W)
    assign x_sq = x * x;

    // Multiply a2 by x^2, extend a2 to 2W bits before multiply to get 2W bits result
    // a2 is W bits, x_sq is 2W bits, so sign-extend a2 to 2W bits before multiply
    // But since x_sq is 2W bits, and a2 is W bits, multiply yields 3W bits,
    // so we must do sign extension carefully:
    // Instead, multiply a2 (W bits) by x_sq (2W bits) directly yields 3W bits,
    // but output y is 2W+1 bits, so we must truncate or saturate.
    // To keep it simple, sign-extend a2 to 2W bits and multiply by x_sq (2W bits) 
    // then truncate to 2W+1 bits.

    // Sign-extend a2 to 2W bits
    logic signed [2*W-1:0] a2_ext = {{(2*W-W){a2[W-1]}}, a2};

    // Multiply a2_ext * x_sq (both 2W bits) -> 4W bits result
    logic signed [4*W-1:0] a2_x_sq_full = a2_ext * x_sq;

    // Truncate or select middle bits to fit 2W+1 bits output
    // Take bits [3W:2W-1] as the result (center bits) for proper scaling
    // But since output is 2W+1 bits, take bits [3W:2W-1] (2W+1 bits)
    assign a2_x_sq = a2_x_sq_full[3*W:2*W-1];

    // Multiply a1 by x (both W bits) -> 2W bits
    logic signed [2*W-1:0] a1_x_full = a1 * x;

    // Sign-extend a1_x_full to 2W+1 bits
    assign a1_x = {{1{a1_x_full[2*W-1]}}, a1_x_full};

    // Sign-extend a0 to 2W+1 bits
    assign a0_ext = {{(2*W+1-W){a0[W-1]}}, a0};

    // Sum all terms
    assign y = a2_x_sq + a1_x + a0_ext;

endmodule
