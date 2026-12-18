module second_largest #(
    parameter WIDTH = 8
)(
    input wire clk,
    input wire resetn,
    input wire [WIDTH-1:0] din,
    output reg [WIDTH-1:0] dout
);

    reg [WIDTH-1:0] largest;
    reg [WIDTH-1:0] second_largest;
    reg seen_one;

    always @(posedge clk) begin
        if (!resetn) begin
            largest <= 0;
            second_largest <= 0;
            dout <= 0;
            seen_one <= 0;
        end else begin
            if (!seen_one) begin
                // First value seen
                largest <= din;
                second_largest <= 0;
                dout <= 0;
                seen_one <= 1;
            end else begin
                if (din > largest) begin
                    second_largest <= largest;
                    largest <= din;
                end else if (din > second_largest) begin
                    second_largest <= din;
                end
                dout <= second_largest;
            end
        end
    end

endmodule
