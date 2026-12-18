module trailing_zeros #(
    parameter DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] din,
    output reg  [$clog2(DATA_WIDTH):0] dout
);

    integer i;
    always @(*) begin
        if (din == 0) begin
            dout = DATA_WIDTH;
        end else begin
            dout = 0;
            for (i = 0; i < DATA_WIDTH; i = i + 1) begin
                if (din[i] == 1'b0)
                    dout = dout + 1;
                else
                    break;
            end
        end
    end

endmodule
