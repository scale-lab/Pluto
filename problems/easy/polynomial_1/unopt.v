module unopt_model (
    input signed [7:0] in_0,
    output signed [15:0] out
);
    wire signed [8:0] x_plus_1 = in_0 + 1; 
    assign out = x_plus_1 * x_plus_1;
endmodule
