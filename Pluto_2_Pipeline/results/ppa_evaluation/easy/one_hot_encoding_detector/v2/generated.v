module onehot_checker #(
    parameter DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] din,
    output wire onehot
);

    assign onehot = (din != 0) && ((din & (din - 1)) == 0);

endmodule
