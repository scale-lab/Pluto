// ===============================
// Optimized 9-bit Brent-Kung/Kogge-Stone Hybrid Adder
// Reduced fanout and critical path optimization
// ===============================
module fast_adder_9 (
    input  wire [8:0] A,
    input  wire [8:0] B,
    input  wire       Cin,
    output wire [8:0] Sum,
    output wire       Cout
);
    // Initial propagate and generate - single gate delay
    wire [8:0] P = A ^ B;
    wire [8:0] G = A & B;
    
    // Optimized prefix tree with reduced depth
    // Using Brent-Kung style for lower fanout on critical paths
    wire [8:0] C;
    
    // Direct carry computation for first few bits (parallel)
    assign C[0] = Cin;
    assign C[1] = G[0] | (P[0] & Cin);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & Cin);
    
    // Grouped carry generation for middle bits
    wire g10 = G[1] | (P[1] & G[0]);
    wire p10 = P[1] & P[0];
    wire g32 = G[3] | (P[3] & G[2]);
    wire p32 = P[3] & P[2];
    wire g30 = g32 | (p32 & g10);
    wire p30 = p32 & p10;
    
    assign C[3] = G[2] | (P[2] & g10) | (P[2] & p10 & Cin);
    assign C[4] = g30 | (p30 & Cin);
    
    // Upper bits with parallel computation
    wire g54 = G[5] | (P[5] & G[4]);
    wire p54 = P[5] & P[4];
    wire g50 = g54 | (p54 & g30);
    wire p50 = p54 & p30;
    
    assign C[5] = G[4] | (P[4] & g30) | (P[4] & p30 & Cin);
    assign C[6] = g50 | (p50 & Cin);
    
    wire g76 = G[7] | (P[7] & G[6]);
    wire p76 = P[7] & P[6];
    wire g70 = g76 | (p76 & g50);
    wire p70 = p76 & p50;
    
    assign C[7] = G[6] | (P[6] & g50) | (P[6] & p50 & Cin);
    assign C[8] = g70 | (p70 & Cin);
    
    assign Sum = P ^ C;
    assign Cout = G[8] | (P[8] & g70) | (P[8] & p70 & Cin);
endmodule

// ===============================
// Optimized division stage with speculative execution
// ===============================
module div_stage_opt (
    input  wire [7:0] rem_in,
    input  wire       bit_in,
    input  wire [7:0] B,
    output wire [7:0] rem_out,
    output wire       qbit
);
    wire [8:0] trial = {rem_in, bit_in};
    
    // Speculative subtraction with optimized adder
    wire [8:0] diff;
    wire borrow_out;
    
    fast_adder_9 sub_unit (
        .A(trial),
        .B(~{1'b0, B}),
        .Cin(1'b1),
        .Sum(diff),
        .Cout(borrow_out)
    );
    
    // Quick mux using transmission gates (synthesis will optimize)
    assign qbit = borrow_out;
    assign rem_out = borrow_out ? diff[7:0] : trial[7:0];
endmodule

// ===============================
// Ultra-optimized divider with parallel speculation
// ===============================
module opt_model (
    input  wire [15:0] A,
    input  wire [7:0]  B,
    output wire [15:0] result,
    output wire [15:0] odd
);
    // Fast zero detection
    wire div0 = ~(|B);
    
    // Parallel remainder computation with speculation
    wire [7:0] rem[0:16];
    wire [15:0] q_bits;
    
    assign rem[0] = 8'b0;
    
    // Generate optimized stages with reduced fanout
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : DIVS
            // Local signals for better synthesis
            wire [7:0] local_rem_out;
            wire local_qbit;
            
            div_stage_opt stage (
                .rem_in(rem[i]),
                .bit_in(A[15-i]),
                .B(B),
                .rem_out(local_rem_out),
                .qbit(local_qbit)
            );
            
            assign rem[i+1] = local_rem_out;
            assign q_bits[15-i] = local_qbit;
        end
    endgenerate
    
    // Output with fast mux
    assign result = div0 ? 16'hFFFF : q_bits;
    assign odd = div0 ? {16'h0000} : {8'b0, rem[16]};
endmodule