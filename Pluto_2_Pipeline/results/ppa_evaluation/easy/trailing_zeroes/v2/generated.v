module count_trailing_zeros #(
    parameter DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] din,
    output wire [$clog2(DATA_WIDTH):0] dout
);

    // Internal signals
    integer i;
    reg [$clog2(DATA_WIDTH):0] count;

    always @(*) begin
        count = 0;
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin
            if (din[i] == 1'b0)
                count = count + 1;
            else
                break;
        end
    end

    assign dout = count;

endmodule
