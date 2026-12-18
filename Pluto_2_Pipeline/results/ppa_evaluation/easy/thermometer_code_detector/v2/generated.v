module thermometer_detector #(
    parameter DATA_WIDTH = 8
) (
    input  wire [DATA_WIDTH-1:0] codeIn,
    output wire                  isThermometer
);
    // Check parameter constraint
    initial begin
        if (DATA_WIDTH < 2) begin
            $error("DATA_WIDTH must be at least 2");
        end
    end

    // Count transitions between adjacent bits
    wire [DATA_WIDTH-2:0] transitions;
    genvar i;
    generate
        for (i = 0; i < DATA_WIDTH-1; i = i + 1) begin : gen_transitions
            assign transitions[i] = codeIn[i] ^ codeIn[i+1];
        end
    endgenerate

    // Count number of transitions
    wire [$clog2(DATA_WIDTH):0] transition_count;
    integer j;
    reg [$clog2(DATA_WIDTH):0] count;
    always @(*) begin
        count = 0;
        for (j = 0; j < DATA_WIDTH-1; j = j + 1) begin
            count = count + transitions[j];
        end
    end
    assign transition_count = count;

    // Check for all zeros or all ones
    wire all_zeros = (codeIn == {DATA_WIDTH{1'b0}});
    wire all_ones  = (codeIn == {DATA_WIDTH{1'b1}});

    // Output logic: exactly one transition and not all zeros or all ones
    assign isThermometer = (transition_count == 1) && !all_zeros && !all_ones;

endmodule
