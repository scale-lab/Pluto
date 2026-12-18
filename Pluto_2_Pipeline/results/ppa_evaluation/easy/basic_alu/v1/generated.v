module simple_alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] a_plus_b,
    output wire [31:0] a_minus_b,
    output wire [31:0] not_a,
    output wire [31:0] a_and_b,
    output wire [31:0] a_or_b,
    output wire [31:0] a_xor_b
);

    assign a_plus_b  = a + b;
    assign a_minus_b = a - b;
    assign not_a     = ~a;
    assign a_and_b   = a & b;
    assign a_or_b    = a | b;
    assign a_xor_b   = a ^ b;

endmodule
