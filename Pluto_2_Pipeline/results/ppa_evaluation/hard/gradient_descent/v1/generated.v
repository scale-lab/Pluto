module gradient_descent_step #(
    parameter DATA_WIDTH = 16,
    parameter FRAC_BITS = 8,
    parameter LR_WIDTH = 8
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     enable,
    input  wire signed [DATA_WIDTH-1:0] gradient,
    input  wire        [LR_WIDTH-1:0]   learning_rate,
    input  wire signed [DATA_WIDTH-1:0] current_weight,
    output reg  signed [DATA_WIDTH-1:0] updated_weight
);

    // Intermediate signals for multiplication
    // gradient * learning_rate results in DATA_WIDTH+LR_WIDTH bits
    wire signed [DATA_WIDTH+LR_WIDTH-1:0] mult_result;
    // After shifting right by FRAC_BITS, result fits in DATA_WIDTH bits
    wire signed [DATA_WIDTH-1:0] scaled_gradient;

    assign mult_result = gradient * $signed({{(DATA_WIDTH-LR_WIDTH){1'b0}}, learning_rate});
    // Adjust fixed-point scaling by shifting right by FRAC_BITS
    assign scaled_gradient = mult_result >>> FRAC_BITS;

    always @(posedge clk) begin
        if (rst) begin
            updated_weight <= {DATA_WIDTH{1'b0}};
        end else if (enable) begin
            updated_weight <= current_weight - scaled_gradient;
        end
    end

endmodule
