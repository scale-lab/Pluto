module multiplier (
    input        clk,
    input        sel,
    input  [7:0] a1,
    input  [7:0] b1,
    input  [7:0] a2,
    input  [7:0] b2,
    output reg [15:0] result
);

    always @(posedge clk) begin
        if (sel)
            result <= a1 * b1;
        else
            result <= a2 * b2;
    end

endmodule
