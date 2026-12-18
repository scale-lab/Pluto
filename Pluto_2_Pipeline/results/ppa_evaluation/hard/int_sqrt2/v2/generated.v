module int_sqrt (
    input  signed [15:0] in_0,
    output signed [7:0] out
);
    reg [7:0] root;
    integer i;
    reg [31:0] rem;
    reg [31:0] root_acc;

    always @* begin
        if (in_0 <= 0) begin
            root = 8'd0;
        end else begin
            rem = {16'd0, in_0[15:0]};
            root_acc = 0;
            root = 0;
            for (i = 7; i >= 0; i = i - 1) begin
                root_acc = (root_acc << 2) | (rem >> 30);
                rem = rem << 2;
                root = root << 1;
                if (root_acc >= ((root << 1) + 1)) begin
                    root_acc = root_acc - ((root << 1) + 1);
                    root = root + 1;
                end
            end
        end
    end

    assign out = root;

endmodule
