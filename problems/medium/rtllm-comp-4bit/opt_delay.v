
module opt_model (
    input  [3:0] A,
    input  [3:0] B,
    output       A_greater,
    output       A_equal,
    output       A_less
);
    // Bit diffs and one-sided wins
    wire [3:0] x = A ^ B;      // 1 where A and B differ
    wire [3:0] g = A & ~B;     // A wins at that bit
    wire [3:0] l = ~A & B;     // B wins at that bit

    // Balanced "no-higher-diff" prefixes (mask lower bits unless all higher equal)
    // n = ~x for convenience; build with a small AND tree to minimize depth
    wire n3 = ~x[3], n2 = ~x[2], n1 = ~x[1], n0 = ~x[0];

    // A_equal with balanced tree (depth: 2 AND levels)
    wire eq_hi = n3 & n2;
    wire eq_lo = n1 & n0;
    assign A_equal = eq_hi & eq_lo;

    // Prefix masks: allow bit i only if all higher bits are equal
    // p3=1 (MSB always allowed), p2 = ~x3, p1 = ~x3 & ~x2, p0 = ~x3 & ~x2 & ~x1
    wire p2 = n3;
    wire p1 = eq_hi;           // n3 & n2
    wire p0 = eq_hi & n1;      // (n3 & n2) & n1

    // First-diff priority: AND with mask, then OR together
    // Map nicely to AOI/OAI cells in ASIC libs; shallow OR tree
    wire win3 = g[3];              // p3 implicit = 1
    wire win2 = g[2] & p2;
    wire win1 = g[1] & p1;
    wire win0 = g[0] & p0;

    wire lose3 = l[3];
    wire lose2 = l[2] & p2;
    wire lose1 = l[1] & p1;
    wire lose0 = l[0] & p0;

    // Balanced OR trees (depth: 2 OR levels)
    assign A_greater = (win3 | win2) | (win1 | win0);
    assign A_less    = (lose3 | lose2) | (lose1 | lose0);
endmodule
