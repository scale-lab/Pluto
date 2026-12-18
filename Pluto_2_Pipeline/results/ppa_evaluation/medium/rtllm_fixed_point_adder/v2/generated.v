module fixed_point_adder #(
    parameter integer Q = 15,
    parameter integer N = 32
) (
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    output wire [N-1:0] c
);
    // Assertions for parameters (synthesis tools may ignore)
    initial begin
        if (N < 2) begin
            $error("Parameter N must be at least 2");
            $finish;
        end
        if (Q < 0 || Q >= N) begin
            $error("Parameter Q must be between 0 and N-1");
            $finish;
        end
    end

    wire sa = a[N-1];
    wire sb = b[N-1];
    wire [N-2:0] A = a[N-2:0];
    wire [N-2:0] B = b[N-2:0];

    wire signs_equal = (sa == sb);

    // Sum modulo 2^(N-1)
    wire [N-1:0] sum_ext = {1'b0, A} + {1'b0, B};
    wire [N-2:0] sum_mod = sum_ext[N-2:0]; // modulo 2^(N-1)

    // Compare magnitudes
    wire A_lt_B = (A < B);
    wire A_eq_B = (A == B);

    // Result sign and magnitude
    reg c_sign;
    reg [N-2:0] c_mag;

    always @(*) begin
        if (signs_equal) begin
            // Same sign: add magnitudes modulo 2^(N-1)
            c_sign = sa;
            c_mag = sum_mod;
        end else begin
            // Opposite signs
            if (A_eq_B) begin
                // Opposite sign and equal magnitude -> positive zero
                c_sign = 1'b0;
                c_mag = { (N-1){1'b0} };
            end else if (A_lt_B) begin
                // magnitude B > A
                c_sign = sb;
                c_mag = B - A;
            end else begin
                // magnitude A > B
                c_sign = sa;
                c_mag = A - B;
            end
        end
    end

    assign c = {c_sign, c_mag};

endmodule
