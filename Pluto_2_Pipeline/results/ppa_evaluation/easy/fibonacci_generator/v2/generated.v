module fibonacci_seq #(
    parameter DATA_WIDTH = 32
)(
    input  wire                   clk,
    input  wire                   resetn,
    output reg  [DATA_WIDTH-1:0] out,
    output reg                    valid
);

    reg [DATA_WIDTH-1:0] fib_n_2;
    reg [DATA_WIDTH-1:0] fib_n_1;

    always @(posedge clk) begin
        if (!resetn) begin
            out     <= {DATA_WIDTH{1'b1}} & 1; // 1
            fib_n_2 <= {DATA_WIDTH{1'b1}} & 1; // F0 = 1
            fib_n_1 <= {DATA_WIDTH{1'b1}} & 1; // F1 = 1
            valid   <= 1'b0;
        end else begin
            if (!valid) begin
                // First valid output after reset release
                out   <= 1;
                valid <= 1'b1;
            end else begin
                // Advance Fibonacci sequence
                out     <= fib_n_1 + fib_n_2;
                fib_n_2 <= fib_n_1;
                fib_n_1 <= out;
                valid   <= 1'b1;
            end
        end
    end

endmodule
