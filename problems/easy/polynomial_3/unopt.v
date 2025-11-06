module unopt_model (
    input clk,
    input rst,
    input signed [7:0] in_0,
    output reg signed [15:0] out
);
    wire signed [8:0] x_minus_3 = in_0 - 3;
    wire signed [8:0] x_plus_2  = in_0 + 2;
    wire signed [15:0] result   = x_minus_3 * x_plus_2;

    always @(posedge clk) begin
        if (rst)
            out <= 16'sd0;
        else
            out <= result;
    end
endmodule
