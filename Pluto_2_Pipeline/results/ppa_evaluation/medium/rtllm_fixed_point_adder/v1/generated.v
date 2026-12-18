module fixed_point_adder #(
    parameter Q = 8,
    parameter N = 16
)(
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    output reg  [N-1:0] c
);

    reg [N-2:0] abs_a;
    reg [N-2:0] abs_b;
    reg [N-1:0] res;
    reg         sign_a;
    reg         sign_b;
    reg [N-1:0] sum_abs;
    reg [N-1:0] diff_abs;
    reg         cmp_abs; // 1 if abs_a >= abs_b else 0

    // Function to get absolute value of fixed-point number (two's complement)
    function [N-2:0] abs_val;
        input [N-1:0] val;
        begin
            if (val[N-1] == 1'b1)
                abs_val = (~val[N-2:0] + 1'b1);
            else
                abs_val = val[N-2:0];
        end
    endfunction

    always @(*) begin
        sign_a = a[N-1];
        sign_b = b[N-1];

        abs_a = abs_val(a);
        abs_b = abs_val(b);

        if (sign_a == sign_b) begin
            // Same sign: add absolute values
            sum_abs = abs_a + abs_b;
            // Handle overflow in sum_abs (N-1 bits + 1 bit)
            if (sum_abs[N-1]) begin
                // Overflow: saturate to max positive or negative
                if (sign_a == 1'b0)
                    res = {1'b0, {N-1{1'b1}}}; // max positive
                else
                    res = {1'b1, {N-1{1'b0}}}; // max negative (most negative number)
            end else begin
                res = {sign_a, sum_abs[N-2:0]};
            end
        end else begin
            // Different signs: subtract smaller abs from larger abs
            if (abs_a >= abs_b) begin
                diff_abs = abs_a - abs_b;
                // If diff_abs is zero, sign is 0 (positive)
                if (diff_abs == 0)
                    res = {1'b0, {N-1{1'b0}}};
                else
                    res = {1'b0, diff_abs};
            end else begin
                diff_abs = abs_b - abs_a;
                if (diff_abs == 0)
                    res = {1'b0, {N-1{1'b0}}};
                else
                    res = {1'b1, diff_abs};
            end
        end

        c = res;
    end

endmodule
