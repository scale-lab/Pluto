module second_largest #(
    parameter DATA_WIDTH = 32
)(
    input  wire                   clk,
    input  wire                   resetn,
    input  wire [DATA_WIDTH-1:0] din,
    output reg  [DATA_WIDTH-1:0] dout
);

    reg [DATA_WIDTH-1:0] largest;
    reg [DATA_WIDTH-1:0] second_largest_val;
    reg [1:0] count; // counts how many values have been sampled (max 2+)

    always @(posedge clk) begin
        if (!resetn) begin
            largest         <= {DATA_WIDTH{1'b0}};
            second_largest_val <= {DATA_WIDTH{1'b0}};
            dout            <= {DATA_WIDTH{1'b0}};
            count           <= 2'b00;
        end else begin
            if (count == 2'b00) begin
                // first value
                largest         <= din;
                second_largest_val <= {DATA_WIDTH{1'b0}};
                dout            <= {DATA_WIDTH{1'b0}};
                count           <= 2'b01;
            end else if (count == 2'b01) begin
                // second value
                if (din >= largest) begin
                    second_largest_val <= largest;
                    largest            <= din;
                end else begin
                    second_largest_val <= din;
                end
                dout  <= (din >= largest) ? largest : din;
                count <= 2'b10;
            end else begin
                // count >= 2
                if (din > largest) begin
                    second_largest_val <= largest;
                    largest            <= din;
                end else if (din >= second_largest_val) begin
                    // din is between largest and second_largest_val or equal to second_largest_val
                    second_largest_val <= din;
                end
                dout <= second_largest_val;
            end
        end
    end

endmodule
