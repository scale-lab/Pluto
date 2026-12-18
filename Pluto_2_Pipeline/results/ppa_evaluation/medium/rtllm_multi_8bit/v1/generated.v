module multiplier_8bit_shift_add (
    input  wire [7:0] A,
    input  wire [7:0] B,
    output reg  [15:0] product
);
    integer i;
    reg [15:0] multiplicand_shifted;

    always @(*) begin
        product = 16'b0;
        multiplicand_shifted = {8'b0, A}; // Extend A to 16 bits for shifting

        for (i = 0; i < 8; i = i + 1) begin
            if (B[i])
                product = product + multiplicand_shifted;
            multiplicand_shifted = multiplicand_shifted << 1;
        end
    end
endmodule
