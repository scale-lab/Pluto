module poly_eval #(
    parameter W = 16
)(
    input  signed [W-1:0] x,
    input  signed [W-1:0] a2,
    input  signed [W-1:0] a1,
    input  signed [W-1:0] a0,
    output signed [2*W:0] y
);
    wire signed [2*W-1:0] x_sq = x * x;
    wire signed [2*W-1:0] term2 = a2 * x_sq;
    wire signed [2*W-1:0] term1 = a1 * x;
    wire signed [2*W:0] sum1 = {term2[2*W-1], term2} + {term1[2*W-1], term1};
    wire signed [2*W:0] a0_ext = {{(W+1){a0[W-1]}}, a0};
    assign y = sum1 + a0_ext;
endmodule
