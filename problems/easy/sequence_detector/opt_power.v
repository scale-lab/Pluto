module opt_model (
  input clk,
  input resetn,
  input din,
  output wire dout
);

    reg [2:0] pattern;
    
    always @(posedge clk) begin
        if (!resetn) begin
            pattern <= 3'b000;
        end else begin
            pattern <= {pattern[1:0], din};
        end
    end
    
    assign dout = (pattern == 3'b101) & ~din;
    
endmodule