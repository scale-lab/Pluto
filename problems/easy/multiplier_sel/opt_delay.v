module opt_model (
    input clk, sel,
    input [7:0] a1, b1, a2, b2,
    output reg [15:0] result  
);
    wire [15:0] product1, product2;
    
    assign product1 = a1 * b1;
    assign product2 = a2 * b2;
    
    always @(posedge clk)
        result <= sel ? product1 : product2;  
    
endmodule