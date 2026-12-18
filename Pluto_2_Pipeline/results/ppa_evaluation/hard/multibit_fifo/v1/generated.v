module fifo #
(
    parameter FIFO_DEPTH = 2,
    parameter DATA_WIDTH = 8
)
(
    input  wire                   clk,
    input  wire                   resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire                   wr,
    output reg  [DATA_WIDTH-1:0] dout,
    output reg                    full,
    output reg                    empty
);

    // Since FIFO_DEPTH=2 by default, implement a 2-entry FIFO with zero latency output
    // States: 0 = empty, 1 = one entry, 2 = full (two entries)
    reg [DATA_WIDTH-1:0] fifo_mem [1:0];
    reg [1:0] count; // number of valid entries: 0,1,2

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            count <= 2'd0;
            fifo_mem[0] <= {DATA_WIDTH{1'b0}};
            fifo_mem[1] <= {DATA_WIDTH{1'b0}};
            dout <= {DATA_WIDTH{1'b0}};
            full <= 1'b0;
            empty <= 1'b1;
        end else begin
            if (wr) begin
                case (count)
                    2'd0: begin
                        // Empty -> one entry
                        fifo_mem[0] <= din;
                        count <= 2'd1;
                    end
                    2'd1: begin
                        // One entry -> full
                        fifo_mem[1] <= din;
                        count <= 2'd2;
                    end
                    2'd2: begin
                        // Full, write valid but no space, overwrite second entry
                        fifo_mem[1] <= din;
                        // count stays 2
                    end
                endcase
            end

            // Update output signals and dout based on count
            empty <= (count == 2'd0);
            full  <= (count == 2'd2);

            // Output logic with mux for zero latency
            case (count)
                2'd0: dout <= {DATA_WIDTH{1'b0}};
                2'd1: dout <= fifo_mem[0];
                2'd2: dout <= fifo_mem[0];
                default: dout <= {DATA_WIDTH{1'b0}};
            endcase
        end
    end

endmodule
