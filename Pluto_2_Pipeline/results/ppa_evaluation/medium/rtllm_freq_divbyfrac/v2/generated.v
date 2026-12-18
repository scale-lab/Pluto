module frac_div_3_5x (
    input  wire clk,
    input  wire rst_n,
    output wire clk_div
);

    localparam integer MUL2_DIV_CLK = 7; // 3.5 * 2

    reg [2:0] cnt;
    reg       div_clk_uneven;
    reg       div_clk_uneven_dly;
    reg       div_clk_uneven_adv;

    // Counter: counts from 0 to 6 (7 cycles)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 3'd0;
        else if (cnt == MUL2_DIV_CLK - 1)
            cnt <= 3'd0;
        else
            cnt <= cnt + 3'd1;
    end

    // Generate uneven divided clock with periods 4 and 3 clk cycles
    // High for 4 cycles, low for 3 cycles
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            div_clk_uneven <= 1'b0;
        else if (cnt < 4)
            div_clk_uneven <= 1'b1;
        else
            div_clk_uneven <= 1'b0;
    end

    // Generate delayed version of div_clk_uneven by half clk period (using negedge clk)
    always @(negedge clk or negedge rst_n) begin
        if (!rst_n)
            div_clk_uneven_dly <= 1'b0;
        else
            div_clk_uneven_dly <= div_clk_uneven;
    end

    // Generate advanced version by sampling div_clk_uneven at negedge clk and assigning at posedge clk
    // This creates a phase advance by half clk period
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            div_clk_uneven_adv <= 1'b0;
        else
            div_clk_uneven_adv <= div_clk_uneven_dly;
    end

    // Final fractional divided clock is OR of delayed and advanced signals
    assign clk_div = div_clk_uneven_adv | div_clk_uneven_dly;

endmodule
