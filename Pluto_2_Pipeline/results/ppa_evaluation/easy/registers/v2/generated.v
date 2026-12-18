module compute_y #(
    parameter W = 16
)(
    input  wire              clk,
    input  wire              resetn,
    input  wire [W-1:0]      a,
    input  wire [W-1:0]      b,
    input  wire [W-1:0]      c,
    input  wire [W-1:0]      d,
    output reg  [2*W-1:0]    y
);

    wire [2*W-1:0] mult_ab = a * b;
    wire [2*W-1:0] sum = mult_ab + c;
    wire [2*W-1:0] prod = sum * d;

    always @(posedge clk) begin
        if (!resetn)
            y <= {2*W{1'b0}};
        else
            y <= prod;
    end

endmodule
