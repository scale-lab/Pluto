module unopt_model #(parameter
    FIZZ=3,
    BUZZ=5,
    MAX_CYCLES=100
) (
    input clk,
    input resetn,
    output logic fizz,
    output logic buzz,
    output logic fizzbuzz
);

    logic [$clog2(MAX_CYCLES)-1:0] counter;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
        end else begin
            if (counter == MAX_CYCLES - 1)
                counter <= 0;
            else
                counter <= counter + 1;
        end
    end

    always_comb begin
        fizz = (counter % FIZZ == 0);
        buzz = (counter % BUZZ == 0);
        fizzbuzz = (fizz && buzz);
    end

endmodule