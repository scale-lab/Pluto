module dot_product (
    input         clk,
    input         resetn,
    input  [7:0]  din,
    output reg        run,
    output reg [17:0] dout
);

    reg [2:0] count;
    reg [7:0] A [0:2];
    reg [7:0] B [0:2];
    reg [17:0] product;

    integer i;

    always @(posedge clk) begin
        if (!resetn) begin
            count <= 3'd0;
            dout <= 18'd0;
            run <= 1'b1;
            for (i = 0; i < 3; i = i + 1) begin
                A[i] <= 8'd0;
                B[i] <= 8'd0;
            end
            product <= 18'd0;
        end else begin
            run <= 1'b0;
            if (count < 3'd6) begin
                case (count)
                    3'd0: A[0] <= din;
                    3'd1: A[1] <= din;
                    3'd2: A[2] <= din;
                    3'd3: B[0] <= din;
                    3'd4: B[1] <= din;
                    3'd5: B[2] <= din;
                endcase
                count <= count + 3'd1;
                dout <= dout; // hold previous value
            end
            if (count == 3'd6) begin
                product = 18'd0;
                for (i = 0; i < 3; i = i + 1) begin
                    product = product + A[i] * B[i];
                end
                dout <= product;
                run <= 1'b1;
                count <= 3'd0;
            end
        end
    end

endmodule
