module divider_16_8_comb (
    input  wire [15:0] A,
    input  wire [7:0]  B,
    output wire [15:0] result,
    output wire [15:0] odd
);
    // Internal signals
    reg [15:0] quotient;
    reg [15:0] remainder;

    integer i;
    reg [15:0] rem_shifted;
    reg [7:0]  rem_high;

    always @(*) begin
        quotient = 16'b0;
        remainder = 16'b0;

        // Start with the highest 8 bits of A as remainder
        remainder[7:0] = A[15:8];

        for (i = 15; i >= 0; i = i - 1) begin
            // Shift remainder left by 1 and bring down next bit of A
            if (i > 7)
                rem_shifted = {remainder[6:0], A[i-8]};
            else
                rem_shifted = {remainder[6:0], A[i]};

            rem_high = rem_shifted[7:0];

            if (rem_high >= B) begin
                quotient[i] = 1'b1;
                remainder[7:0] = rem_high - B;
            end else begin
                quotient[i] = 1'b0;
                remainder[7:0] = rem_high;
            end

            remainder[15:8] = 0;
        end
    end

    assign result = quotient;
    assign odd = remainder;

endmodule
