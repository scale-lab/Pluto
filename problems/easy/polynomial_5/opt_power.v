module opt_model (
    input signed [7:0] in_0, 
    input signed [7:0] in_1, 
    output signed [15:0] out
);
    wire signed [15:0] ab = in_0 * in_1;
    assign out = ab <<< 2; 
endmodule
