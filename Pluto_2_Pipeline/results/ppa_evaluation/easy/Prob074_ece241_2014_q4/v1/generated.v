module fsm (
    input clk,
    input x,
    output z
);

    reg q_xor, q_and, q_or;

    wire d_xor, d_and, d_or;

    // XOR gate: inputs x and q_xor
    assign d_xor = x ^ q_xor;

    // AND gate: inputs x and ~q_and
    assign d_and = x & (~q_and);

    // OR gate: inputs x and ~q_or
    assign d_or = x | (~q_or);

    // Sequential logic: D flip-flops with synchronous reset to 0 at start
    initial begin
        q_xor = 0;
        q_and = 0;
        q_or  = 0;
    end

    always @(posedge clk) begin
        q_xor <= d_xor;
        q_and <= d_and;
        q_or  <= d_or;
    end

    // Three-input NOR gate: inputs q_xor, q_and, q_or
    assign z = ~(q_xor | q_and | q_or);

endmodule
