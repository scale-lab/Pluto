module unopt_model (
    input clk,
    input rst,
    input signed [7:0] in_0,
    output reg signed [31:0] out
);
    wire signed [8:0] x_plus_2 = in_0 + 2;
    wire signed [17:0] square  = x_plus_2 * x_plus_2;
    wire signed [31:0] result  = square + square + square;

    always @(posedge clk) begin
        if (rst)
            out <= 32'sd0;
        else
            out <= result;
    end
endmodule
