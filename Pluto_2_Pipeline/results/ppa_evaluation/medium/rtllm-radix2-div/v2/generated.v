module radix2_divider_8bit (
    input  wire        clk,
    input  wire        rst,
    input  wire        sign,
    input  wire        opn_valid,
    input  wire        res_ready,
    input  wire [7:0]  dividend,
    input  wire [7:0]  divisor,
    output reg         res_valid,
    output reg [15:0]  result
);

    // States
    localparam IDLE = 1'b0;
    localparam BUSY = 1'b1;

    reg state;

    // Internal registers
    reg [7:0] op_dividend;
    reg [7:0] op_divisor;
    reg       op_sign;

    reg [3:0] step_cnt;

    // Extended registers for division
    // For unsigned: remainder is 9 bits (to hold shifted bits)
    // For signed: use signed arithmetic with 9-bit remainder
    reg [8:0] remainder;
    reg [7:0] quotient;

    // Internal signals for signed operation
    wire signed [7:0] s_dividend = op_dividend;
    wire signed [7:0] s_divisor  = op_divisor;
    reg  signed [8:0] s_remainder;
    reg  signed [7:0] s_quotient;

    // Flags for sign of operands
    reg dividend_neg;
    reg divisor_neg;

    // Temporary variables for next step
    reg [8:0] remainder_shifted;
    reg [8:0] remainder_sub;
    reg [8:0] remainder_add;

    // Division step logic
    always @(posedge clk) begin
        if (rst) begin
            state      <= IDLE;
            res_valid  <= 1'b0;
            result     <= 16'd0;
            step_cnt   <= 4'd0;
            op_dividend<= 8'd0;
            op_divisor <= 8'd0;
            op_sign    <= 1'b0;
            remainder  <= 9'd0;
            quotient   <= 8'd0;
            dividend_neg <= 1'b0;
            divisor_neg  <= 1'b0;
        end else begin
            case(state)
                IDLE: begin
                    res_valid <= 1'b0;
                    if (opn_valid && !res_valid) begin
                        // Capture operands and sign
                        op_dividend <= dividend;
                        op_divisor  <= divisor;
                        op_sign    <= sign;

                        // Determine signs for signed division
                        dividend_neg <= sign && (dividend[7] == 1'b1);
                        divisor_neg  <= sign && (divisor[7] == 1'b1);

                        // Initialize quotient and remainder
                        quotient  <= 8'd0;

                        // Initialize remainder depending on sign and operands
                        if (sign) begin
                            // Signed division: remainder starts as abs(dividend)
                            // quotient starts at 0
                            // remainder is 9 bits to hold shifted bits
                            if (dividend[7]) begin
                                remainder <= {1'b0, (~dividend + 1'b1)};
                            end else begin
                                remainder <= {1'b0, dividend};
                            end
                        end else begin
                            // Unsigned division
                            remainder <= 9'd0;
                        end

                        step_cnt <= 4'd0;
                        state <= BUSY;
                    end
                end

                BUSY: begin
                    // Perform one division step per clock cycle
                    // Shift remainder left by 1, bring in next dividend bit
                    // For unsigned: remainder and quotient are unsigned
                    // For signed: operate on absolute values, fix signs at end

                    if (step_cnt < 8) begin
                        // Shift remainder left by 1
                        remainder_shifted = {remainder[7:0], op_dividend[7 - step_cnt]};

                        if (sign) begin
                            // Signed division on abs values
                            // remainder_shifted is positive or zero
                            // subtract divisor abs
                            remainder_sub = remainder_shifted - (divisor_neg ? (~op_divisor + 1'b1) : op_divisor);

                            if (!remainder_sub[8]) begin
                                // remainder_sub >= 0
                                remainder <= remainder_sub;
                                quotient <= {quotient[6:0], 1'b1};
                            end else begin
                                // remainder_sub < 0
                                remainder <= remainder_shifted;
                                quotient <= {quotient[6:0], 1'b0};
                            end
                        end else begin
                            // Unsigned division
                            remainder_sub = remainder_shifted - op_divisor;
                            if (!remainder_sub[8]) begin
                                remainder <= remainder_sub;
                                quotient <= {quotient[6:0], 1'b1};
                            end else begin
                                remainder <= remainder_shifted;
                                quotient <= {quotient[6:0], 1'b0};
                            end
                        end

                        step_cnt <= step_cnt + 1'b1;
                    end else begin
                        // Division complete, fix signs if signed division
                        if (sign) begin
                            // quotient sign = dividend_sign ^ divisor_sign
                            // remainder sign = dividend_sign
                            s_quotient = quotient;
                            s_remainder = remainder[7:0];

                            if (dividend_neg ^ divisor_neg)
                                s_quotient = -s_quotient;

                            if (dividend_neg)
                                s_remainder = -s_remainder;

                            quotient  <= s_quotient;
                            remainder <= {1'b0, s_remainder[7:0]};
                        end

                        // Pack result: remainder upper 8 bits, quotient lower 8 bits
                        result <= {remainder[7:0], quotient};
                        res_valid <= 1'b1;
                        state <= IDLE;
                    end
                end
            endcase

            // Result consumption
            if (res_valid && res_ready) begin
                res_valid <= 1'b0;
                // Do not accept new request on this edge
                // state remains IDLE, waiting for next opn_valid
            end
        end
    end

endmodule
