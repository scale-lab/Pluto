module int_log2 (
    input  signed [15:0] in_0,
    output reg signed [7:0] out
);
    integer i;
    always @(*) begin
        if (in_0 <= 0) begin
            out = 8'd0;
        end else begin
            out = 8'd0;
            for (i = 15; i >= 0; i = i - 1) begin
                if (in_0[i]) begin
                    out = i;
                    disable for;
                end
            end
        end
    end
endmodule
