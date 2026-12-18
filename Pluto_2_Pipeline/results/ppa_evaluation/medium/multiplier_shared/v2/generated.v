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

    reg [DATA_WIDTH-1:0] op_a;
    reg [DATA_WIDTH-1:0] op_b;
    reg [2*DATA_WIDTH-1:0] product;

    always @(*) begin
        case (operation)
            2'b00: begin
                op_a = in1;
                op_b = in2;
            end
            2'b01: begin
                op_a = in3;
                op_b = in4;
            end
            2'b10: begin
                op_a = in1;
                op_b = in3;
            end
            2'b11: begin
                op_a = in2;
                op_b = in4;
            end
            default: begin
                op_a = {DATA_WIDTH{1'b0}};
                op_b = {DATA_WIDTH{1'b0}};
            end
        endcase
        product = op_a * op_b;
    end

    always @(posedge clk) begin
        if (rst) begin
            result <= {2*DATA_WIDTH{1'b0}};
        end else begin
            result <= product;
        end
    end

endmodule
