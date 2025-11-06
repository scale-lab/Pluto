module opt_model #(parameter
  DATA_WIDTH = 32
) (
  input  [DATA_WIDTH-1:0] din,
  output logic onehot
);
  assign onehot = (|din) & ~(|(din & (din - 1)));
endmodule



