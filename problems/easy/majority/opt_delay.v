module opt_model (
 input a, b, c,
 output out
);
  assign out = (a & b) ? 1'b1 : 
               (b & c) ? 1'b1 :
               (a & c) ? 1'b1 : 1'b0;
endmodule