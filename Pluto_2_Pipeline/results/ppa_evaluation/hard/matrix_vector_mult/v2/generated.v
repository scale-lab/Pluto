module matrix_vector_mul_4x4 #(
    parameter DATA_WIDTH = 8
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire signed [16*DATA_WIDTH-1:0] matrix_flat,
    input  wire signed [4*DATA_WIDTH-1:0]  vector_flat,
    output reg  signed [4*(2*DATA_WIDTH)-1:0] result_flat
);

    // Internal signals for unpacked matrix and vector elements
    wire signed [DATA_WIDTH-1:0] M [0:3][0:3];
    wire signed [DATA_WIDTH-1:0] V [0:3];

    // Unpack matrix elements (row-major)
    genvar r, c;
    generate
        for (r = 0; r < 4; r = r + 1) begin : UNPACK_MATRIX_ROW
            for (c = 0; c < 4; c = c + 1) begin : UNPACK_MATRIX_COL
                assign M[r][c] = matrix_flat[(r*4 + c)*DATA_WIDTH +: DATA_WIDTH];
            end
        end
    endgenerate

    // Unpack vector elements
    generate
        for (c = 0; c < 4; c = c + 1) begin : UNPACK_VECTOR
            assign V[c] = vector_flat[c*DATA_WIDTH +: DATA_WIDTH];
        end
    endgenerate

    // Internal accumulation width: 2*DATA_WIDTH bits to hold sum of 4 products
    // Each product is DATA_WIDTH * DATA_WIDTH = 2*DATA_WIDTH bits signed
    // Sum of 4 products fits in 2*DATA_WIDTH bits with wrap-around (modular arithmetic)
    reg signed [2*DATA_WIDTH-1:0] R [0:3];

    integer i;

    always @(posedge clk) begin
        if (rst) begin
            result_flat <= {4{ {(2*DATA_WIDTH){1'b0}} }};
            for (i = 0; i < 4; i = i + 1) begin
                R[i] <= {(2*DATA_WIDTH){1'b0}};
            end
        end else begin
            // Compute each row sum
            for (i = 0; i < 4; i = i + 1) begin
                // Multiply and accumulate with wrap-around by truncation
                // Use wider intermediate to avoid synthesis issues
                // but final stored value is truncated to 2*DATA_WIDTH bits
                // sum = M[i][0]*V[0] + M[i][1]*V[1] + M[i][2]*V[2] + M[i][3]*V[3]
                // Each product is signed [2*DATA_WIDTH-1:0]
                // Sum is signed [2*DATA_WIDTH-1:0], wrapping naturally by truncation
                R[i] <= $signed(M[i][0]) * $signed(V[0]) +
                        $signed(M[i][1]) * $signed(V[1]) +
                        $signed(M[i][2]) * $signed(V[2]) +
                        $signed(M[i][3]) * $signed(V[3]);
            end

            // Pack results into result_flat
            result_flat <= {R[3], R[2], R[1], R[0]};
        end
    end

endmodule
