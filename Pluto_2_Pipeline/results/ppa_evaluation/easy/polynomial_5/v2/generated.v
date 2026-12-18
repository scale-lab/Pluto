module compute_y (
    input  signed [7:0]  in_0,
    input  signed [7:0]  in_1,
    output signed [15:0] out
);
    // Using algebraic identity: (a+b)^2 - (a-b)^2 = 4*a*b
    wire signed [15:0] product = in_0 * in_1;
    assign out = product <<< 2;
endmodule
