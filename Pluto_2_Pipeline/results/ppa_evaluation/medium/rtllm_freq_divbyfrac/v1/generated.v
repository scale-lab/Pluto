module frac_div_3_5x (
    input  wire clk,
    input  wire rst_n,
    output wire clk_div
);

    // Parameters
    localparam MUL2_DIV_CLK = 7; // 3.5x division -> 7 cycles for double-edge counting

    // Counter for clock cycles
    reg [2:0] cnt;

    // Intermediate divided clocks (uneven periods: 4 and 3 cycles)
    reg clk_div_uneven;

    // Phase shifted clocks
    reg clk_div_delayed;
    reg clk_div_advanced;

    // Counter logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 3'd0;
        else if (cnt == MUL2_DIV_CLK - 1)
            cnt <= 3'd0;
        else
            cnt <= cnt + 3'd1;
    end

    // Generate uneven divided clock with periods 4 and 3 cycles
    // High for 4 cycles, low for 3 cycles
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_div_uneven <= 1'b0;
        else if (cnt < 4)
            clk_div_uneven <= 1'b1;
        else
            clk_div_uneven <= 1'b0;
    end

    // Generate delayed clock by half clock period (using negedge clk)
    always @(negedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_div_delayed <= 1'b0;
        else
            clk_div_delayed <= clk_div_uneven;
    end

    // Generate advanced clock by half clock period (shift clk_div_uneven forward)
    // We can generate advanced clock by sampling clk_div_uneven at posedge clk and outputting at negedge clk
    // But since clk_div_delayed is clk_div_uneven delayed by half clk, clk_div_advanced can be clk_div_uneven sampled at negedge clk and output at posedge clk
    reg clk_div_uneven_negedge;
    always @(negedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_div_uneven_negedge <= 1'b0;
        else
            clk_div_uneven_negedge <= clk_div_uneven;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_div_advanced <= 1'b0;
        else
            clk_div_advanced <= clk_div_uneven_negedge;
    end

    // Final fractional divided clock output: OR of delayed and advanced clocks
    assign clk_div = clk_div_delayed | clk_div_advanced;

endmodule
