module radix2_divider_8bit (
    input           clk,
    input           rst,
    input           sign,
    input   [7:0]   dividend,
    input   [7:0]   divisor,
    input           opn_valid,
    output reg      res_valid,
    output reg [15:0] result
);

    reg [8:0] SR;           // Shift register: [8] remainder sign bit, [7:0] remainder/quotient bits
    reg [7:0] NEG_DIVISOR;  // Negated divisor absolute value
    reg [3:0] cnt;          // Counter from 1 to 8
    reg       start_cnt;    // Start signal for division process

    reg [7:0] abs_dividend;
    reg [7:0] abs_divisor;

    reg dividend_neg;
    reg divisor_neg;

    wire [8:0] sub_res;
    wire       sub_carry;

    // Compute absolute values and signs
    always @(*) begin
        if (sign) begin
            dividend_neg = dividend[7];
            divisor_neg  = divisor[7];
            abs_dividend = dividend_neg ? (~dividend + 1) : dividend;
            abs_divisor  = divisor_neg  ? (~divisor  + 1) : divisor;
        end else begin
            dividend_neg = 1'b0;
            divisor_neg  = 1'b0;
            abs_dividend = dividend;
            abs_divisor  = divisor;
        end
    end

    // Negated divisor for subtraction: 2's complement of abs_divisor
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            NEG_DIVISOR <= 8'd0;
        end else if (opn_valid && !res_valid) begin
            NEG_DIVISOR <= (~abs_divisor) + 1'b1;
        end
    end

    // Subtraction: SR[8:1] + NEG_DIVISOR
    // SR[8:1] is 8 bits remainder part
    assign {sub_carry, sub_res} = {1'b0, SR[8:1]} + {1'b0, NEG_DIVISOR};

    // Division process
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            SR        <= 9'd0;
            cnt       <= 4'd0;
            start_cnt <= 1'b0;
            res_valid <= 1'b0;
            result    <= 16'd0;
        end else begin
            if (opn_valid && !res_valid) begin
                // Start operation
                // Initialize SR with abs_dividend shifted left by 1 bit
                SR        <= {1'b0, abs_dividend} << 1;
                cnt       <= 4'd1;
                start_cnt <= 1'b1;
                res_valid <= 1'b0;
            end else if (start_cnt) begin
                if (cnt[3]) begin
                    // cnt reached 8 (MSB of cnt is set)
                    start_cnt <= 1'b0;
                    cnt       <= 4'd0;

                    // Final remainder and quotient extraction
                    // SR[8:1] is remainder, SR[0] is last quotient bit
                    // Compose remainder and quotient 8-bit each
                    // remainder = SR[8:1]
                    // quotient = SR[7:0] (bits shifted in during division)
                    // Adjust signs if signed operation

                    // Prepare remainder and quotient before sign correction
                    reg [7:0] final_rem;
                    reg [7:0] final_quo;
                    reg       rem_neg;
                    reg       quo_neg;

                    final_rem = SR[8:1];
                    final_quo = SR[7:0];

                    rem_neg = dividend_neg;
                    quo_neg = dividend_neg ^ divisor_neg;

                    // Signed correction for remainder
                    if (sign && rem_neg && (final_rem != 8'd0)) begin
                        final_rem = (~final_rem) + 1'b1;
                    end

                    // Signed correction for quotient
                    if (sign && quo_neg && (final_quo != 8'd0)) begin
                        final_quo = (~final_quo) + 1'b1;
                    end

                    result <= {final_rem, final_quo};
                    res_valid <= 1'b1;

                end else begin
                    // Division iteration
                    cnt <= cnt + 1'b1;

                    if (sub_carry) begin
                        // subtraction result >= 0, shift left and insert 1
                        SR <= {sub_res[7:0], SR[0], 1'b1};
                    end else begin
                        // subtraction result < 0, shift left and insert 0
                        SR <= {SR[7:0], SR[0], 1'b0};
                    end
                end
            end else if (res_valid && !opn_valid) begin
                // Result consumed, clear res_valid
                res_valid <= 1'b0;
            end
        end
    end

endmodule
