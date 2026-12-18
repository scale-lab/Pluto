module piso_shift #(
    parameter DATA_WIDTH = 32
)(
    input  wire                  clk,
    input  wire                  resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire                  din_en,
    output reg                   dout
);

    reg [DATA_WIDTH-1:0] shift_reg;
    reg [$clog2(DATA_WIDTH):0] bit_cnt; // enough bits to count DATA_WIDTH

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            shift_reg <= {DATA_WIDTH{1'b0}};
            bit_cnt   <= 0;
            dout      <= 1'b0;
        end else begin
            if (din_en) begin
                // Load new data and restart shifting
                shift_reg <= din;
                bit_cnt   <= 1;
                dout      <= din[0];
            end else if (bit_cnt != 0 && bit_cnt < DATA_WIDTH) begin
                // Shift out next bit
                dout      <= shift_reg[bit_cnt];
                bit_cnt   <= bit_cnt + 1;
            end else if (bit_cnt == DATA_WIDTH) begin
                // All bits output, output zero and stop shifting
                dout    <= 1'b0;
                bit_cnt <= 0;
            end else begin
                // Idle state, output zero
                dout <= 1'b0;
            end
        end
    end

endmodule
