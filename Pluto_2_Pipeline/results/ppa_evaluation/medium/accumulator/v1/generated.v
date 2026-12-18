module pipelined_accumulator (
    input wire clk,
    input wire rst,
    input wire [7:0] x,
    output reg [15:0] out
);

    reg [15:0] sum_stage [0:3];
    reg [1:0] count;

    always @(posedge clk) begin
        if (rst) begin
            sum_stage[0] <= 16'd0;
            sum_stage[1] <= 16'd0;
            sum_stage[2] <= 16'd0;
            sum_stage[3] <= 16'd0;
            out <= 16'd0;
            count <= 2'd0;
        end else begin
            sum_stage[0] <= x;
            sum_stage[1] <= sum_stage[0] + x;
            sum_stage[2] <= sum_stage[1] + x;
            sum_stage[3] <= sum_stage[2] + x;

            count <= count + 2'd1;

            if (count == 2'd3) begin
                out <= sum_stage[3];
            end
        end
    end

endmodule
