module opt_model (
    input signed [7:0] in_0,
    output signed [15:0] out
);
    wire signed [15:0] x_squared = in_0 * in_0;
    wire signed [15:0] two_x     = in_0 <<< 1; 
    assign out = x_squared + two_x + 16'sd1;
endmodule
