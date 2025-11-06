module opt_model (
 input a, b, c,
 output out
);
  assign out = (a & b) | (b & c) | (a & c);
endmodule