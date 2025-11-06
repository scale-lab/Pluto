module opt_model (
  input clk,
  input resetn,
  input din,
  output reg dout
);
  
  reg din_prev;
  
  always @(posedge clk) begin
    if (!resetn) begin
      din_prev <= 0;
      dout <= 0;
    end else begin
      din_prev <= din;
      dout <= din && !din_prev;
    end
  end

endmodule

