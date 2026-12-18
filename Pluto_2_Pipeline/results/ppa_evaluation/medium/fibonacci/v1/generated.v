module fibonacci (
    input  signed [7:0]  in_0,
    output reg signed [15:0] out
);
    integer i;
    reg signed [15:0] fib0, fib1, fib_next;
    reg signed [7:0] n;

    always @(*) begin
        n = in_0;
        // Handle negative input: output 0
        if (n < 0) begin
            out = 16'sd0;
        end else if (n == 0) begin
            out = 16'sd0;
        end else if (n == 1) begin
            out = 16'sd1;
        end else begin
            fib0 = 16'sd0;
            fib1 = 16'sd1;
            for (i = 2; i <= n; i = i + 1) begin
                fib_next = fib0 + fib1;
                fib0 = fib1;
                fib1 = fib_next;
            end
            out = fib1;
        end
    end
endmodule
