module opt_model(
    input  [7:0] din,
    output [255:0] dout
);
  reg [255:0] dout_r;
  integer i;

  always @* begin
    dout_r = {256{1'b0}};
    for (i = 0; i < 256; i = i + 1) begin
      if (i < (din + 1)) begin
         dout_r[i] = 1'b1;
      end
    end
  end

  assign dout = dout_r;

endmodule



