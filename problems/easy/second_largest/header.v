module opt_model #(parameter
  DATA_WIDTH = 32
) (
  input clk,
  input resetn,
  input [DATA_WIDTH-1:0] din,
  output wire [DATA_WIDTH-1:0] dout
);