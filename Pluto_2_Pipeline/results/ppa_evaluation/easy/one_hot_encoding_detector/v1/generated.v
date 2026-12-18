module onehot_checker #(parameter WIDTH = 8) (
    input  wire [WIDTH-1:0] din,
    output wire             onehot
);
    assign onehot = (din != 0) && ((din & (din - 1)) == 0);
endmodule
