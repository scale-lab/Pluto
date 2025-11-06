module unopt_model (
 input a, b, c,
 output out
);
  
  reg [1:0] count;
  reg result;
  
  always @(*) begin
    count = a + b + c;
    
    if (count == 2'b00)
      result = 1'b0;
    else if (count == 2'b01)
      result = 1'b0;
    else if (count == 2'b10)
      result = 1'b1;
    else 
      result = 1'b1;
  end
  
  assign out = result;
endmodule