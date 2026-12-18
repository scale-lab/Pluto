module dot_product_3x3 (
    input  wire        clk,
    input  wire        resetn,
    input  wire [7:0]  din,
    output reg  [17:0] dout,
    output reg         run
);

    reg [7:0] a1, a2, a3, b1, b2, b3;
    reg [2:0] count;

    always @(posedge clk) begin
        if (!resetn) begin
            // Reset behavior
            count <= 3'd0;
            dout  <= 18'd0;
            run   <= 1'b1;
            a1 <= 8'd0; a2 <= 8'd0; a3 <= 8'd0;
            b1 <= 8'd0; b2 <= 8'd0; b3 <= 8'd0;
        end else begin
            run <= 1'b0;
            case (count)
                3'd0: begin
                    a1 <= din;
                    count <= 3'd1;
                end
                3'd1: begin
                    a2 <= din;
                    count <= 3'd2;
                end
                3'd2: begin
                    a3 <= din;
                    count <= 3'd3;
                end
                3'd3: begin
                    b1 <= din;
                    count <= 3'd4;
                end
                3'd4: begin
                    b2 <= din;
                    count <= 3'd5;
                end
                3'd5: begin
                    b3 <= din;
                    // Compute dot product
                    dout <= a1*b1 + a2*b2 + a3*b3;
                    run <= 1'b1;
                    count <= 3'd0;
                end
                default: count <= 3'd0;
            endcase
        end
    end

endmodule
