module unopt_model (
    input [7:0] a, b,
    output greater
);
    assign greater = (a > b);
endmodule