module opt_model (
    input wire clk,
    input wire rst,
    input signed [7:0] in_0,
    output reg signed [31:0] out
);
    reg signed [8:0] x_plus_2;

    reg signed [17:0] square;

    always @(posedge clk ) begin
        if (rst) begin
            x_plus_2 <= 0;
            square   <= 0;
            out      <= 0;
        end else begin
            x_plus_2 <= in_0 + 2;

            square <= x_plus_2 * x_plus_2;

            out <= 3 * square;
        end
    end
endmodule
