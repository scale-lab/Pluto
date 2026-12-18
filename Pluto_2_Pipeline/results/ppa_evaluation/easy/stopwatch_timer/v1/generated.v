module stopwatch_timer (
    input clk,
    input reset,
    input start,
    input stop,
    output reg [$clog2(MAX)-1:0] count
);
    parameter MAX = 100; // Define MAX as needed

    reg running;

    always @(posedge clk) begin
        if (reset) begin
            count <= 0;
            running <= 0;
        end else if (stop) begin
            running <= 0;
        end else if (start) begin
            running <= 1;
        end

        if (running) begin
            if (count == MAX - 1)
                count <= 0;
            else
                count <= count + 1;
        end
    end
endmodule
