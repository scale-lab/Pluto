module int_sqrt (
    input  signed [15:0] in_0,
    output reg signed [7:0] out
);

    integer i;
    reg [15:0] x_abs;
    reg [15:0] res;
    reg [15:0] bit;

    always @(*) begin
        if (in_0 < 0) begin
            out = 0;
        end else begin
            x_abs = in_0;
            res = 0;
            bit = 1 << 14; // The second highest bit set (1 << 14 = 16384)

            // Find the highest power of four <= x_abs
            while (bit > x_abs)
                bit = bit >> 2;

            while (bit != 0) begin
                if (x_abs >= res + bit) begin
                    x_abs = x_abs - (res + bit);
                    res = (res >> 1) + bit;
                end else begin
                    res = res >> 1;
                end
                bit = bit >> 2;
            end

            // res now contains the integer square root
            // Clamp to 8-bit signed range (0 to 181)
            if (res > 181)
                out = 8'd181;
            else
                out = res[7:0];
        end
    end

endmodule
