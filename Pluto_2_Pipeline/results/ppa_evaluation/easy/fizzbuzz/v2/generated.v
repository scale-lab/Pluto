module fizzbuzz_counter #(
    parameter integer FIZZ = 3,
    parameter integer BUZZ = 5,
    parameter integer MAX_CYCLES = 100
)(
    input  wire clk,
    input  wire resetn,
    output wire fizz,
    output wire buzz,
    output wire fizzbuzz
);

    // Validate parameters at elaboration time
    initial begin
        if (FIZZ <= 0) $error("FIZZ must be positive");
        if (BUZZ <= 0) $error("BUZZ must be positive");
        if (MAX_CYCLES < 2) $error("MAX_CYCLES must be >= 2");
    end

    // Width of counter to hold MAX_CYCLES-1
    localparam COUNTER_WIDTH = $clog2(MAX_CYCLES);

    reg [COUNTER_WIDTH-1:0] counter;

    // Counter logic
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

    // Divisibility functions
    // Use modulus operator for combinational outputs
    wire fizz_divisible = (counter % FIZZ) == 0;
    wire buzz_divisible = (counter % BUZZ) == 0;

    // Outputs combinationally assigned
    assign fizz = (!resetn) ? 1'b1 : fizz_divisible;
    assign buzz = (!resetn) ? 1'b1 : buzz_divisible;
    assign fizzbuzz = (!resetn) ? 1'b1 : (fizz_divisible & buzz_divisible);

endmodule
