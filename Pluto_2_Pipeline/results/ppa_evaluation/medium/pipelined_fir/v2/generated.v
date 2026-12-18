module fir4 (
    input clk,
    input rst,
    input signed [7:0] x,
    output reg signed [15:0] y
);

    // Coefficients
    localparam signed [7:0] h0 = 8'sd2;
    localparam signed [7:0] h1 = 8'sd3;
    localparam signed [7:0] h2 = 8'sd1;
    localparam signed [7:0] h3 = 8'sd4;

    // Sample history registers
    reg signed [7:0] x1, x2, x3;

    always @(posedge clk) begin
        if (rst) begin
            x1 <= 8'sd0;
            x2 <= 8'sd0;
            x3 <= 8'sd0;
            y  <= 16'sd0;
        end else begin
            // Shift samples
            x1 <= x;
            x2 <= x1;
            x3 <= x2;

            // Compute filter output
            // h0*x[n] + h1*x[n-1] + h2*x[n-2] + h3*x[n-3]
            // All multiplications produce 16-bit signed results
            // Sum fits in 16 bits as per spec (no saturation)
            y <= (h0 * x) + (h1 * x1) + (h2 * x2) + (h3 * x3);
        end
    end

endmodule
