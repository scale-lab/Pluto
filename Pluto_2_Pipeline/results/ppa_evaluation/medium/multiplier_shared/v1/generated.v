module multiplier_selector #(
    parameter DATA_WIDTH = 16
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire [DATA_WIDTH-1:0]   in1,
    input  wire [DATA_WIDTH-1:0]   in2,
    input  wire [DATA_WIDTH-1:0]   in3,
    input  wire [DATA_WIDTH-1:0]   in4,
    input  wire [1:0]               operation,
    output reg  [2*DATA_WIDTH-1:0] result
);

    reg [2*DATA_WIDTH-1:0] mult_result;

    always @(*) begin
        case (operation)
            2'b00: mult_result = in1 * in2;
            2'b01: mult_result = in3 * in4;
            2'b10: mult_result = in1 * in3;
            2'b11: mult_result = in2 * in4;
            default: mult_result = {2*DATA_WIDTH{1'b0}};
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            result <= {2*DATA_WIDTH{1'b0}};
        end else begin
            result <= mult_result;
        end
    end

endmodule
