module unopt_model (
    input signed [7:0] in_0,
    input signed [7:0] in_1,
    output signed [15:0] out
);
    wire signed [8:0] a_plus_b  = in_0 + in_1;
    wire signed [8:0] a_minus_b = in_0 - in_1;
    wire signed [15:0] a_plus_b_sq  = a_plus_b  * a_plus_b;
    wire signed [15:0] a_minus_b_sq = a_minus_b * a_minus_b;

    assign out = a_plus_b_sq - a_minus_b_sq;
endmodule
