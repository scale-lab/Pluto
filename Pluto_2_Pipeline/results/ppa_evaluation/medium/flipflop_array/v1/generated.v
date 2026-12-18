module rf_1rw (
    input wire clk,
    input wire resetn,
    input wire [7:0] din,
    input wire [2:0] addr,
    input wire wr,
    input wire rd,
    output reg [7:0] dout,
    output reg error
);

    reg [7:0] rf [7:0];
    reg [7:0] written_mask;

    integer i;

    always @(posedge clk) begin
        if (!resetn) begin
            dout <= 8'b0;
            error <= 1'b0;
            written_mask <= 8'b0;
            for (i = 0; i < 8; i = i + 1) begin
                rf[i] <= 8'b0;
            end
        end else begin
            // Reset outputs by default
            dout <= 8'b0;
            error <= 1'b0;

            if (wr && rd) begin
                // Both read and write asserted: error
                error <= 1'b1;
                dout <= 8'b0;
            end else if (wr) begin
                // Write operation
                rf[addr] <= din;
                written_mask[addr] <= 1'b1;
                dout <= 8'b0;
                error <= 1'b0;
            end else if (rd) begin
                // Read operation
                if (written_mask[addr]) begin
                    dout <= rf[addr];
                    error <= 1'b0;
                end else begin
                    dout <= 8'b0;
                    error <= 1'b0;
                end
            end else begin
                // No operation
                dout <= 8'b0;
                error <= 1'b0;
            end
        end
    end

endmodule
