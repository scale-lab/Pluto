module fifo_history_buffer #(
    parameter DATA_WIDTH = 8
)(
    input  wire                  clk,
    input  wire                  resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire                  wr,
    output wire [DATA_WIDTH-1:0] dout,
    output wire                  full,
    output wire                  empty
);

    // Occupancy encoding:
    // 0 = empty
    // 1 = one entry
    // 2 = two entries (full)
    reg [1:0] occupancy;

    reg [DATA_WIDTH-1:0] entry_older;
    reg [DATA_WIDTH-1:0] entry_newer;

    // Output logic combinationally reflects oldest retained word or zero if empty
    assign dout = (occupancy == 0) ? {DATA_WIDTH{1'b0}} :
                  (occupancy == 1) ? entry_newer :
                  entry_older;

    assign empty = (occupancy == 0);
    assign full  = (occupancy == 2);

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            occupancy  <= 0;
            // internal storage need not be cleared
        end else begin
            if (wr) begin
                case (occupancy)
                    0: begin
                        // empty -> one entry
                        entry_newer <= din;
                        occupancy <= 1;
                    end
                    1: begin
                        // one entry -> two entries
                        entry_older <= entry_newer;
                        entry_newer <= din;
                        occupancy <= 2;
                    end
                    2: begin
                        // full -> full, discard oldest, shift newer to older, new din newest
                        entry_older <= entry_newer;
                        entry_newer <= din;
                        // occupancy stays 2
                    end
                    default: begin
                        occupancy <= 0;
                    end
                endcase
            end
            // else wr==0: retain current state
        end
    end

endmodule
