module opt_model (
    input clk,
    input [7:0] in,
    output reg out
);
    always @(posedge clk) begin
        out <= ^in;  
    end
endmodule
