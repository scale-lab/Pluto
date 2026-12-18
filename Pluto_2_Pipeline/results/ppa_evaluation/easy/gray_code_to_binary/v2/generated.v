module gray_to_bin #(parameter DATA_WIDTH = 16) (
    input  wire [DATA_WIDTH-1:0] gray,
    output wire [DATA_WIDTH-1:0] bin
);
    genvar i;
    generate
        for (i = DATA_WIDTH-1; i >= 0; i = i - 1) begin : gen_bin_bits
            if (i == DATA_WIDTH-1) begin
                assign bin[i] = gray[i];
            end else begin
                assign bin[i] = bin[i+1] ^ gray[i];
            end
        end
    endgenerate
endmodule
