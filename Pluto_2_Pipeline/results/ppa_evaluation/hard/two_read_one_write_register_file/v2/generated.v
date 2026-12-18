module regfile_2r1w #(
    parameter DATA_WIDTH = 32
)(
    input  wire                   clk,
    input  wire                   resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire [4:0]             wad1,
    input  wire [4:0]             rad1,
    input  wire [4:0]             rad2,
    input  wire                   wen1,
    input  wire                   ren1,
    input  wire                   ren2,
    output reg  [DATA_WIDTH-1:0] dout1,
    output reg  [DATA_WIDTH-1:0] dout2,
    output reg                    collision
);

    // Storage array and validity bits
    reg [DATA_WIDTH-1:0] mem [31:0];
    reg                  valid [31:0];

    integer i;

    always @(posedge clk) begin
        if (!resetn) begin
            // Reset outputs and validity bits
            dout1     <= {DATA_WIDTH{1'b0}};
            dout2     <= {DATA_WIDTH{1'b0}};
            collision <= 1'b0;
            for (i = 0; i < 32; i = i + 1) begin
                valid[i] <= 1'b0;
            end
            // Suppress writes on reset (do not write mem)
        end else begin
            // Write operation
            if (wen1) begin
                mem[wad1] <= din;
                valid[wad1] <= 1'b1;
            end

            // Collision detection
            collision <= (wen1 && ren1 && (wad1 == rad1)) ||
                         (wen1 && ren2 && (wad1 == rad2)) ||
                         (ren1 && ren2 && (rad1 == rad2));

            // Read port 1
            if (!ren1) begin
                dout1 <= {DATA_WIDTH{1'b0}};
            end else if (wen1 && (wad1 == rad1)) begin
                // Write-first forwarding
                dout1 <= din;
            end else if (valid[rad1]) begin
                dout1 <= mem[rad1];
            end else begin
                dout1 <= {DATA_WIDTH{1'b0}};
            end

            // Read port 2
            if (!ren2) begin
                dout2 <= {DATA_WIDTH{1'b0}};
            end else if (wen1 && (wad1 == rad2)) begin
                // Write-first forwarding
                dout2 <= din;
            end else if (valid[rad2]) begin
                dout2 <= mem[rad2];
            end else begin
                dout2 <= {DATA_WIDTH{1'b0}};
            end
        end
    end

endmodule
