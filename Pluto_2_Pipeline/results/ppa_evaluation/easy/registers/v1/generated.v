module compute_y (
    input wire clk,
    input wire resetn,
    input wire [15:0] a,
    input wire [15:0] b,
    input wire [15:0] c,
    input wire [15:0] d,
    output reg [31:0] y
);

    reg [31:0] mult_ab;
    reg [31:0] sum;
    reg [47:0] mult_sum_d;

    always @(posedge clk) begin
        if (!resetn) begin
            mult_ab <= 32'd0;
            sum <= 32'd0;
            mult_sum_d <= 48'd0;
            y <= 32'd0;
        end else begin
            mult_ab <= a * b;
            sum <= mult_ab + c;
            mult_sum_d <= sum * d;
            y <= mult_sum_d[31:0];
        end
    end

endmodule
