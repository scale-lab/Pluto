module fsm (
    input clk,
    input x,
    output z
);
    reg A, B, C;

    wire A_next = A ^ x;
    wire B_next = (~B) & x;
    wire C_next = (~C) | x;

    assign z = ~(A | B | C);

    initial begin
        A = 1'b0;
        B = 1'b0;
        C = 1'b0;
    end

    always @(posedge clk) begin
        A <= A_next;
        B <= B_next;
        C <= C_next;
    end
endmodule
