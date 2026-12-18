module dual_edge_ff (
    input  wire clk,
    input  wire d,
    output wire q
);

    reg q_pos;
    reg q_neg;

    // Capture on rising edge
    always @(posedge clk) begin
        q_pos <= d;
    end

    // Capture on falling edge
    always @(negedge clk) begin
        q_neg <= d;
    end

    // Output muxed based on clk level
    assign q = clk ? q_pos : q_neg;

endmodule
