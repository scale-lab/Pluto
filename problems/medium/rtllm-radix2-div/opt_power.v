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

    // ========================================
    // EXTREME AREA: Pack everything into minimal bits
    // ========================================
    reg [15:0] SR;
    reg [8:0] NEG_DIV;  // Keep this as we need it during computation
    reg [2:0] state_info; // {quotient_neg, dividend_neg, running}
    reg [2:0] cnt;
    
    wire running = state_info[0];
    wire dividend_neg = state_info[1];
    wire quotient_neg = state_info[2];
    
    // Arithmetic unit
    wire CO;
    wire [8:0] sub_result;
    assign {CO, sub_result} = {1'b0, SR[15:8]} + NEG_DIV;
    
    // State machine combined with counter
    wire start = ~running & opn_valid & ~res_valid;
    wire last = (cnt == 3'd7);
    
    always @(posedge clk) begin
        if(rst) begin
            SR <= 0;
            NEG_DIV <= 0;
            state_info <= 0;
            cnt <= 0;
        end
        else if(start) begin
            // Pack all initialization
            cnt <= 0;
            state_info <= {
                sign & (dividend[7] ^ divisor[7]),  // quotient_neg
                sign & dividend[7],                  // dividend_neg  
                1'b1                                 // running
            };
            
            // Compute and store NEG_DIVISOR
            NEG_DIV <= (sign & divisor[7]) ? 
                       {1'b1, divisor} : 
                       (~{1'b0, divisor} + 1'b1);
            
            // Initialize SR
            SR <= {7'b0, 
                   (sign & dividend[7]) ? (~dividend + 1'b1) : dividend, 
                   1'b0};
        end
        else if(running) begin
            if(last) begin
                state_info[0] <= 0;  // Clear running
                cnt <= 0;
                SR[15:8] <= CO ? sub_result[7:0] : SR[15:8];
                SR[0] <= CO;
            end
            else begin
                cnt <= cnt + 1;
                SR <= {CO ? sub_result[6:0] : SR[14:8], 
                       SR[7:1], CO, 1'b0};
            end
        end
    end
    
    // Output generation
    wire [7:0] REMAINER = SR[15:8];
    wire [7:0] QUOTIENT = SR[7:0];
    
    assign result = {
        dividend_neg ? (~REMAINER + 1'b1) : REMAINER,
        quotient_neg ? (~QUOTIENT + 1'b1) : QUOTIENT
    };
    
    // Valid signal
    always @(posedge clk) begin
        res_valid <= rst ? 0 : 
                     (running & last) ? 1 :
                     (res_valid & res_ready) ? 0 : res_valid;
    end

endmodule