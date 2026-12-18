module fixed_point_subtractor #(parameter Q = 8, parameter N = 16) (
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    output reg  [N-1:0] c
);

    reg [N-1:0] res;
    wire sign_a = a[N-1];
    wire sign_b = b[N-1];

    // Function to get absolute value of fixed-point number
    function [N-1:0] abs_val;
        input [N-1:0] val;
        begin
            if (val[N-1] == 1'b1)
                abs_val = (~val) + 1'b1;
            else
                abs_val = val;
        end
    endfunction

    // Compare absolute values: returns 1 if abs(a) > abs(b), else 0
    function abs_gt;
        input [N-1:0] val1;
        input [N-1:0] val2;
        reg [N-1:0] abs1, abs2;
        begin
            abs1 = abs_val(val1);
            abs2 = abs_val(val2);
            abs_gt = (abs1 > abs2);
        end
    endfunction

    always @(*) begin
        if (sign_a == sign_b) begin
            // Same sign subtraction: c = a - b, sign same as inputs
            res = a - b;
            // If result is zero, sign bit forced to 0
            if (res == 0)
                res[N-1] = 1'b0;
        end else begin
            // Different sign subtraction: effectively addition of abs values
            // Determine which abs is greater
            if (abs_gt(a, b)) begin
                // abs(a) > abs(b)
                res = abs_val(a) + abs_val(b);
                // Sign is sign of a
                res[N-1] = sign_a;
            end else if (abs_gt(b, a)) begin
                // abs(b) > abs(a)
                res = abs_val(a) + abs_val(b);
                // Sign is sign of b
                res[N-1] = sign_b;
            end else begin
                // abs(a) == abs(b), result zero
                res = {N{1'b0}};
            end
        end

        // Handle zero result sign bit explicitly
        if (res == 0)
            res[N-1] = 1'b0;

        c = res;
    end

endmodule
