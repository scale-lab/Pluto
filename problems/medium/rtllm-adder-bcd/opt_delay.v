module opt_model (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,   // corrected BCD sum 0..9
    output wire       Cout   // tens carry
);
    // 1) Cheap 4-bit ripple add (let synth infer)
    wire [3:0] s;
    wire       c4;
    assign {c4, s} = A + B + Cin;

    // 2) Minimal BCD-correction detect: K = (sum > 9)
    //    Equivalent to: K = c4 | (s3 & (s2 | s1))
    wire K = c4 | (s[3] & (s[2] | s[1]));

    // 3) Add 6 (0110) iff K, using tiny 3-bit ripple over bits 1..3
    //    Bit0 unchanged
    wire       sum0   = s[0];

    // bit1: +K
    wire       sum1   = s[1] ^ K;
    wire       c1_fix = s[1] & K;

    // bit2: +(K + c1_fix)
    wire       add2   = K ^ c1_fix;
    wire       sum2   = s[2] ^ add2;
    wire       c2_fix = (s[2] & add2) | (K & c1_fix);

    // bit3: +c2_fix
    wire       sum3   = s[3] ^ c2_fix;

    // 4) Select corrected or raw sum with K as the control, but avoid a 4-bit mux:
    //    For K=0: Sum = s
    //    For K=1: Sum = {sum3, sum2, sum1, sum0}
    //    Implement as conditional wiring per bit (keeps logic shallow & small)
    assign Sum[0] = sum0;                 // same for K=0/1
    assign Sum[1] = K ? sum1 : s[1];
    assign Sum[2] = K ? sum2 : s[2];
    assign Sum[3] = K ? sum3 : s[3];

    // 5) BCD carry-out is the correction flag
    assign Cout  = K;
endmodule