module fir_4tap_pipelined (
    input wire clk,
    input wire rst,
    input wire [7:0] x,
    output reg [15:0] y
);

    // 4-tap coefficients (8-bit each), example coefficients can be changed as needed
    // For demonstration, let's define some example coefficients:
    // You can replace these with your actual coefficients.
    localparam signed [7:0] c0 = 8'sd1;
    localparam signed [7:0] c1 = 8'sd2;
    localparam signed [7:0] c2 = 8'sd3;
    localparam signed [7:0] c3 = 8'sd4;

    // Pipeline registers for input samples (signed)
    reg signed [7:0] x_reg0, x_reg1, x_reg2, x_reg3;

    // Pipeline registers for partial products (signed 16-bit)
    reg signed [15:0] p0, p1, p2, p3;

    // Pipeline registers for sum stages (signed 16-bit)
    reg signed [15:0] sum01, sum23;
    reg signed [15:0] sum;

    always @(posedge clk) begin
        if (rst) begin
            x_reg0 <= 8'sd0;
            x_reg1 <= 8'sd0;
            x_reg2 <= 8'sd0;
            x_reg3 <= 8'sd0;

            p0 <= 16'sd0;
            p1 <= 16'sd0;
            p2 <= 16'sd0;
            p3 <= 16'sd0;

            sum01 <= 16'sd0;
            sum23 <= 16'sd0;
            sum <= 16'sd0;

            y <= 16'sd0;
        end else begin
            // Shift input samples through pipeline registers
            x_reg0 <= x;
            x_reg1 <= x_reg0;
            x_reg2 <= x_reg1;
            x_reg3 <= x_reg2;

            // Multiply coefficients by samples (pipelined)
            p0 <= c0 * x_reg0;
            p1 <= c1 * x_reg1;
            p2 <= c2 * x_reg2;
            p3 <= c3 * x_reg3;

            // Sum partial products in pipeline stages
            sum01 <= p0 + p1;
            sum23 <= p2 + p3;

            sum <= sum01 + sum23;

            // Register output
            y <= sum;
        end
    end

endmodule
