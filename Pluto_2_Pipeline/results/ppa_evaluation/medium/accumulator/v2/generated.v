module accumulator_4samples (
    input wire clk,
    input wire rst,
    input wire [7:0] x,
    output reg [15:0] out
);

    reg [15:0] sum;
    reg [1:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sum <= 16'd0;
            count <= 2'd0;
            out <= 16'd0;
        end else begin
            sum <= sum + x;
            count <= count + 1'b1;
            if (count == 2'd3) begin
                out <= sum + x;
                sum <= 16'd0;
                count <= 2'd0;
            end
        end
    end

endmodule
