module count_ones #(parameter WIDTH = 8) (
    input  wire [WIDTH-1:0] din,
    output wire [$clog2(WIDTH+1)-1:0] dout
);
    integer i;
    reg [$clog2(WIDTH+1)-1:0] count;

    always @(*) begin
        count = 0;
        for (i = 0; i < WIDTH; i = i + 1) begin
            count = count + din[i];
        end
    end

    assign dout = count;
endmodule
