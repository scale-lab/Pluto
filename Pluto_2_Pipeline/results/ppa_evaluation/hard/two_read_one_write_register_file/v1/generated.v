module rf_2r1w #(
    parameter DATA_WIDTH = 32
)(
    input  wire                     clk,
    input  wire                     resetn,
    input  wire [DATA_WIDTH-1:0]   din,
    input  wire [4:0]              wad1,
    input  wire [4:0]              rad1,
    input  wire [4:0]              rad2,
    input  wire                    wen1,
    input  wire                    ren1,
    input  wire                    ren2,
    output reg  [DATA_WIDTH-1:0]  dout1,
    output reg  [DATA_WIDTH-1:0]  dout2,
    output reg                     collision
);

    // 32-entry register file
    reg [DATA_WIDTH-1:0] mem [31:0];
    // Track which addresses have been written to
    reg [31:0] written;

    integer i;

    // Write operation
    always @(posedge clk) begin
        if (!resetn) begin
            // Reset memory and written flags
            for (i = 0; i < 32; i = i + 1) begin
                mem[i] <= {DATA_WIDTH{1'b0}};
            end
            written <= 32'b0;
        end else begin
            if (wen1) begin
                mem[wad1] <= din;
                written[wad1] <= 1'b1;
            end
        end
    end

    // Read operation and outputs
    always @(posedge clk) begin
        if (!resetn) begin
            dout1 <= {DATA_WIDTH{1'b0}};
            dout2 <= {DATA_WIDTH{1'b0}};
        end else begin
            // dout1
            if (ren1 && written[rad1])
                dout1 <= mem[rad1];
            else
                dout1 <= {DATA_WIDTH{1'b0}};

            // dout2
            if (ren2 && written[rad2])
                dout2 <= mem[rad2];
            else
                dout2 <= {DATA_WIDTH{1'b0}};
        end
    end

    // Collision detection combinational
    always @(*) begin
        // Count how many of the three addresses are equal
        // collision = 1 if at least two out of three addresses are equal
        // Addresses: wad1, rad1, rad2
        // Check pairs:
        // wad1 == rad1
        // wad1 == rad2
        // rad1 == rad2
        if ((wad1 == rad1) || (wad1 == rad2) || (rad1 == rad2))
            collision = 1'b1;
        else
            collision = 1'b0;

        // During reset collision = 0
        if (!resetn)
            collision = 1'b0;
    end

endmodule
