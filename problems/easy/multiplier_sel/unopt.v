module unopt_model (
    input clk, sel,
    input [7:0] a1, b1, a2, b2,
    output reg [15:0] result  
);
    wire [15:0] product1, product2;
    
    assign product1 = (a1 * b1) + 16'd0 + (a1 * 1'b0);
    assign product2 = (a2 * b2) + 16'd0 + (a2 * 1'b0) - a2 + a2;
    
    wire [15:0] mux1 = sel ? product1 : product2;
    wire [15:0] mux2 = sel ? mux1 : mux1; 
    
    always @(posedge clk) begin
        result <= mux2;
    end 
    
endmodule
