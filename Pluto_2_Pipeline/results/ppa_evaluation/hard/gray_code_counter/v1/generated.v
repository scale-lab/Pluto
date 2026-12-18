module gray_counter_8bit (
    input wire clk,
    input wire resetn,
    output reg [7:0] out
);

    reg [7:0] binary_count;

    always @(posedge clk) begin
        if (!resetn) begin
            binary_count <= 8'b0;
            out <= 8'b0;
        end else begin
            binary_count <= binary_count + 1;
            out <= (binary_count + 1) ^ ((binary_count + 1) >> 1);
        end
    end

endmodule
