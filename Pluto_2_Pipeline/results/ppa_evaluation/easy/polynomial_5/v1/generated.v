module polynomial_compute (
    input  signed [7:0] in_0,
    input  signed [7:0] in_1,
    output signed [15:0] out
);
    wire signed [8:0] sum;
    wire signed [8:0] diff;
    wire signed [17:0] sum_sq;
    wire signed [17:0] diff_sq;

    assign sum = in_0 + in_1;
    assign diff = in_0 - in_1;
    assign sum_sq = sum * sum;
    assign diff_sq = diff * diff;
    assign out = sum_sq - diff_sq;

endmodule
