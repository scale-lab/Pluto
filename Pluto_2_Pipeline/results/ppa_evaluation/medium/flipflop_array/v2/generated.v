module regfile_1rw (
    input  logic        clk,
    input  logic        resetn,
    input  logic [7:0]  din,
    input  logic [2:0]  addr,
    input  logic        wr,
    input  logic        rd,
    output logic [7:0]  dout,
    output logic        error
);

    logic [7:0] mem [7:0];
    logic [7:0] dout_reg;
    logic       error_reg;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            // Reset all storage entries, dout, and error to zero
            mem[0] <= 8'b0;
            mem[1] <= 8'b0;
            mem[2] <= 8'b0;
            mem[3] <= 8'b0;
            mem[4] <= 8'b0;
            mem[5] <= 8'b0;
            mem[6] <= 8'b0;
            mem[7] <= 8'b0;
            dout_reg <= 8'b0;
            error_reg <= 1'b0;
        end else begin
            if (wr && rd) begin
                // Both wr and rd asserted: retain mem, dout=0, error=1
                dout_reg <= 8'b0;
                error_reg <= 1'b1;
            end else if (wr && !rd) begin
                // Write operation
                mem[addr] <= din;
                dout_reg <= 8'b0;
                error_reg <= 1'b0;
            end else if (!wr && rd) begin
                // Read operation
                dout_reg <= mem[addr];
                error_reg <= 1'b0;
            end else begin
                // wr=0, rd=0: retain mem, dout=0, error=0
                dout_reg <= 8'b0;
                error_reg <= 1'b0;
            end
        end
    end

    assign dout = dout_reg;
    assign error = error_reg;

endmodule
