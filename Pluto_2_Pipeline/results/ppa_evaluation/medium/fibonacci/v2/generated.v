module fibonacci_comb (
    input  signed [7:0]  in_0,
    output signed [15:0] out
);
    integer i;
    reg signed [15:0] fib0, fib1, fibn;

    always @(*) begin
        if (in_0 <= 0) begin
            fibn = 16'sd0;
        end else begin
            fib0 = 16'sd0;
            fib1 = 16'sd1;
            for (i = 2; i <= in_0; i = i + 1) begin
                fibn = fib0 + fib1;
                fib0 = fib1;
                fib1 = fibn;
            end
            if (in_0 == 1)
                fibn = 16'sd1;
        end
    end

    assign out = fibn;

endmodule
