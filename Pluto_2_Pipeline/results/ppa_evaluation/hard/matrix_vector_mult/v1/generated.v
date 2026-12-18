module matrix_vector_mult #(
    parameter DATA_WIDTH = 8
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire signed [16*DATA_WIDTH-1:0] matrix_flat,
    input  wire signed [4*DATA_WIDTH-1:0]  vector_flat,
    output reg  signed [4*2*DATA_WIDTH-1:0] result_flat
);

    // Internal signals for matrix and vector elements
    wire signed [DATA_WIDTH-1:0] matrix [0:3][0:3];
    wire signed [DATA_WIDTH-1:0] vector [0:3];
    reg  signed [2*DATA_WIDTH-1:0] mult [0:3][0:3];
    reg  signed [2*DATA_WIDTH+2:0] sum [0:3]; // sum width to hold 4*mult max plus some margin

    integer i, j;

    // Unpack matrix_flat into matrix array (row-major)
    generate
        genvar r, c;
        for (r = 0; r < 4; r = r + 1) begin : UNPACK_MATRIX_ROW
            for (c = 0; c < 4; c = c + 1) begin : UNPACK_MATRIX_COL
                assign matrix[r][c] = matrix_flat[(16 - (r*4 + c))*DATA_WIDTH - 1 -: DATA_WIDTH];
            end
        end
    endgenerate

    // Unpack vector_flat into vector array
    generate
        for (i = 0; i < 4; i = i + 1) begin : UNPACK_VECTOR
            assign vector[i] = vector_flat[(4 - i)*DATA_WIDTH - 1 -: DATA_WIDTH];
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            result_flat <= 0;
        end else begin
            // Multiply elements
            for (i = 0; i < 4; i = i + 1) begin
                for (j = 0; j < 4; j = j + 1) begin
                    mult[i][j] = matrix[i][j] * vector[j];
                end
            end

            // Sum products for each row
            for (i = 0; i < 4; i = i + 1) begin
                sum[i] = mult[i][0] + mult[i][1] + mult[i][2] + mult[i][3];
            end

            // Pack sums into result_flat (4 elements, each 2*DATA_WIDTH bits)
            // result_flat is [4*2*DATA_WIDTH-1:0], elements packed in order 0..3
            result_flat <= {
                sum[0][2*DATA_WIDTH-1:0],
                sum[1][2*DATA_WIDTH-1:0],
                sum[2][2*DATA_WIDTH-1:0],
                sum[3][2*DATA_WIDTH-1:0]
            };
        end
    end

endmodule
