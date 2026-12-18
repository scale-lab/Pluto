module divide_by_power_of_two #(
    parameter DIV_LOG2 = 1,
    parameter DIN_WIDTH = 16,
    parameter DOUT_WIDTH = DIN_WIDTH
)(
    input  wire signed [DIN_WIDTH-1:0] din,
    output reg  signed [DOUT_WIDTH-1:0] dout
);

    // Calculate divisor
    localparam integer DIVISOR = 1 << DIV_LOG2;

    // Intermediate values
    wire signed [DIN_WIDTH:0] shifted; // one bit wider for rounding
    wire signed [DIN_WIDTH:0] remainder;
    wire signed [DIN_WIDTH:0] half_divisor = DIVISOR >> 1;

    // Divide and remainder
    wire signed [DIN_WIDTH-1:0] quotient = din >>> DIV_LOG2;
    wire signed [DIN_WIDTH-1:0] rem = din & (DIVISOR - 1);

    // Determine if remainder >= half divisor for rounding
    wire round_up = (rem >= half_divisor);

    // Rounded result before saturation
    wire signed [DIN_WIDTH:0] rounded = quotient + (round_up ? 1 : 0);

    // Saturation limits
    localparam signed [DOUT_WIDTH-1:0] MAX_VAL = {1'b0, {(DOUT_WIDTH-1){1'b1}}};
    localparam signed [DOUT_WIDTH-1:0] MIN_VAL = - (1 << (DOUT_WIDTH-1));

    always @* begin
        // Saturate if overflow
        if (rounded > MAX_VAL)
            dout = MAX_VAL;
        else if (rounded < MIN_VAL)
            dout = MIN_VAL;
        else
            dout = rounded[DOUT_WIDTH-1:0];
    end

endmodule
