module fibonacci_seq (
    input wire clk,
    input wire resetn,
    output reg [31:0] out,
    output reg valid
);

    reg [31:0] fib_n_2;
    reg [31:0] fib_n_1;

    always @(posedge clk) begin
        if (!resetn) begin
            fib_n_2 <= 32'd1;
            fib_n_1 <= 32'd1;
            out <= 32'd1;
            valid <= 1'b0;
        end else begin
            out <= fib_n_1;
            valid <= 1'b1;
            {fib_n_2, fib_n_1} <= {fib_n_1, fib_n_1 + fib_n_2};
        end
    end

endmodule
