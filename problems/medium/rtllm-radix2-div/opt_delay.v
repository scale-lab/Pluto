`timescale 1ns/1ps
module opt_model(
    input wire clk,
    input wire rst,
    input wire [7:0] dividend,    
    input wire [7:0] divisor,    
    input wire sign,       

    input wire opn_valid,   
    output reg res_valid,   
    input wire res_ready,   
    output wire [15:0] result
);

    reg [7:0] dividend_save, divisor_save;
    reg [15:0] SR;                  
    reg [8:0] NEG_DIVISOR;        
    

    reg dividend_sign_save;
    reg quotient_sign_save;
    
    wire [7:0] REMAINDER = SR[15:8];
    wire [7:0] QUOTIENT = SR[7:0];

    wire [7:0] dividend_abs = (sign & dividend[7]) ? (~dividend + 1'b1) : dividend;
    

    wire CO;
    wire [8:0] sub_result;
    
    // Use standard addition for subtraction (NEG_DIVISOR is already negated)
    assign {CO, sub_result} = {1'b0, REMAINDER} + NEG_DIVISOR;
    
    // Simplified MUX
    wire [8:0] mux_result = CO ? sub_result : {1'b0, REMAINDER};
    
    // Fixed counter - using standard counter like unopt model
    reg [3:0] cnt;
    reg start_cnt;
    
    // Main datapath
    always @(posedge clk) begin
        if(rst) begin
            SR <= 16'b0;
            dividend_save <= 8'b0;
            divisor_save <= 8'b0;
            dividend_sign_save <= 1'b0;
            quotient_sign_save <= 1'b0;
            NEG_DIVISOR <= 9'b0;
            cnt <= 4'b0;
            start_cnt <= 1'b0;
        end
        else if(~start_cnt & opn_valid & ~res_valid) begin
            // Start iteration
            cnt <= 4'b0001;
            start_cnt <= 1'b1;
            
            // Save inputs
            dividend_save <= dividend;
            divisor_save <= divisor;
            dividend_sign_save <= sign & dividend[7];
            quotient_sign_save <= sign & (dividend[7] ^ divisor[7]);
            
            // Initialize SR with left shift built-in
            SR <= {7'b0, dividend_abs, 1'b0}; 
            
            // Compute NEG_DIVISOR (two's complement for subtraction)
            NEG_DIVISOR <= (sign & divisor[7]) ? {1'b1, divisor} : (~{1'b0, divisor} + 1'b1);
        end
        else if(start_cnt) begin
            if(cnt[3]) begin    
                // Last iteration (cnt = 8)
                cnt <= 4'b0;
                start_cnt <= 1'b0;
                
                SR[15:8] <= mux_result[7:0];
                SR[0] <= CO;
            end
            else begin
                // Regular iteration
                cnt <= cnt + 1'b1;
                
                // Shift and update
                SR[15:0] <= {mux_result[6:0], SR[7:1], CO, 1'b0}; 
            end
        end
    end
    
    // Output with sign adjustment
    wire [7:0] remainder_final = dividend_sign_save ? (~REMAINDER + 1'b1) : REMAINDER;
    wire [7:0] quotient_final = quotient_sign_save ? (~QUOTIENT + 1'b1) : QUOTIENT;
    assign result = {remainder_final, quotient_final};
    
    // Valid signal logic
    wire data_go = res_valid & res_ready;
    
    always @(posedge clk) begin
        if(rst)
            res_valid <= 1'b0;
        else if(cnt[3] & start_cnt)  // Check both cnt[3] and start_cnt
            res_valid <= 1'b1;
        else if(data_go)
            res_valid <= 1'b0;
    end

endmodule