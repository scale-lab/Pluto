module fixed_point_subtractor #(
    parameter integer Q = 15,
    parameter integer N = 32
) (
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    output wire [N-1:0] c
);
    // Parameter checks (synthesis tools may ignore)
    initial begin
        if (N < 2) begin
            $error("Parameter N must be at least 2");
        end
        if (Q < 0 || Q > N-1) begin
            $error("Parameter Q must be between 0 and N-1");
        end
    end

    localparam M = 1 << (N-1);

    wire sa = a[N-1];
    wire sb = b[N-1];
    wire [N-2:0] A = a[N-2:0];
    wire [N-2:0] B = b[N-2:0];

    reg [N-2:0] mag;
    reg sign;

    wire [N-1:0] A_ext = {1'b0, A};
    wire [N-1:0] B_ext = {1'b0, B};

    always @* begin
        if (sa == sb) begin
            // same sign: magnitude = (A - B) mod M
            // subtraction modulo M means normal subtraction truncated to N-1 bits
            // Use subtraction with wrap-around by truncation
            mag = (A - B) & ((1 << (N-1)) - 1);
            sign = sa; // sign is sa even if mag == 0
        end else begin
            // different signs: magnitude = (A + B) mod M
            // addition modulo M means normal addition truncated to N-1 bits
            mag = (A + B) & ((1 << (N-1)) - 1);
            if (mag == 0) begin
                sign = 1'b0;
            end else if (A > B) begin
                sign = sa;
            end else begin
                sign = ~sa;
            end
        end
    end

    assign c = {sign, mag};

endmodule
