module frequency_divider (
    input  wire CLK_in,
    input  wire RST,
    output reg  CLK_50,
    output reg  CLK_10,
    output reg  CLK_1
);

    reg [5:0] count_10_1; // Enough bits to count to 50

    always @(posedge CLK_in or posedge RST) begin
        if (RST) begin
            CLK_50    <= 1'b0;
            CLK_10    <= 1'b0;
            CLK_1     <= 1'b0;
            count_10_1 <= 6'd0;
        end else begin
            // CLK_50 toggles every rising edge
            CLK_50 <= ~CLK_50;

            // Increment counter for CLK_10 and CLK_1
            if (count_10_1 == 6'd49) begin
                count_10_1 <= 6'd0;
            end else begin
                count_10_1 <= count_10_1 + 6'd1;
            end

            // Toggle CLK_10 every 5 counts (on counts 4,9,14,...)
            if ((count_10_1 % 6'd5) == 6'd4) begin
                CLK_10 <= ~CLK_10;
            end

            // Toggle CLK_1 every 50 counts (on count 49)
            if (count_10_1 == 6'd49) begin
                CLK_1 <= ~CLK_1;
            end
        end
    end

endmodule
