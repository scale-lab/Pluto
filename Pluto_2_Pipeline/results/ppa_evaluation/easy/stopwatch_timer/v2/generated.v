module stopwatch_timer #(
    parameter integer DATA_WIDTH = 16,
    parameter integer MAX = 99
) (
    input  wire                   clk,
    input  wire                   reset,
    input  wire                   start,
    input  wire                   stop,
    output reg  [DATA_WIDTH-1:0] count
);

    // Validate parameters
    initial begin
        if (DATA_WIDTH <= 0) begin
            $error("DATA_WIDTH must be positive");
            $finish;
        end
        if (MAX < 0 || MAX >= (1 << DATA_WIDTH)) begin
            $error("MAX must be a nonnegative integer representable by DATA_WIDTH bits");
            $finish;
        end
    end

    reg running;

    always @(posedge clk) begin
        if (reset) begin
            count   <= {DATA_WIDTH{1'b0}};
            running <= 1'b0;
        end else if (stop) begin
            running <= 1'b0;
            // count retains current value
        end else if (start || running) begin
            running <= 1'b1;
            if (count == MAX) begin
                count <= {DATA_WIDTH{1'b0}};
            end else begin
                count <= count + 1'b1;
            end
        end else begin
            // retain count and remain stopped
            running <= 1'b0;
        end
    end

endmodule
