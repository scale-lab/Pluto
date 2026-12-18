module fizzbuzz_counter #(
    parameter MAX_CYCLES = 100,
    parameter FIZZ = 3,
    parameter BUZZ = 5
)(
    input  wire clk,
    input  wire resetn,
    output reg  fizz,
    output reg  buzz,
    output reg  fizzbuzz
);

    reg [$clog2(MAX_CYCLES)-1:0] counter;

    // Increment counter with wrap-around
    always @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
        end else begin
            if (counter == MAX_CYCLES - 1)
                counter <= 0;
            else
                counter <= counter + 1;
        end
    end

    // Compute fizz, buzz, fizzbuzz outputs
    always @(*) begin
        if (!resetn) begin
            fizz = 1'b1;
            buzz = 1'b1;
            fizzbuzz = 1'b1;
        end else begin
            fizz = (counter % FIZZ == 0);
            buzz = (counter % BUZZ == 0);
            fizzbuzz = fizz & buzz;
        end
    end

endmodule
