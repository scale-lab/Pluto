module gray_code_counter #(
    parameter DATA_WIDTH = 8
)(
    input  wire                   clk,
    input  wire                   resetn,
    output reg  [DATA_WIDTH-1:0] out
);

    reg [DATA_WIDTH-1:0] binary_count;

    always @(posedge clk) begin
        if (!resetn) begin
            binary_count <= 0;
            out <= 0;
        end else begin
            binary_count <= binary_count + 1;
            out <= (binary_count + 1) ^ ((binary_count + 1) >> 1);
        end
    end

endmodule
