module thermometer_detector #(parameter DATA_WIDTH = 16) (
    input  wire [DATA_WIDTH-1:0] codeIn,
    output wire                  isThermometer
);

    // Check for zeros followed by ones pattern: 0...0 1...1
    // This means codeIn has a single transition from 0 to 1
    wire zero_to_one_transition;
    assign zero_to_one_transition = (codeIn & (codeIn + 1'b1)) == 0;

    // Check for ones followed by zeros pattern: 1...1 0...0
    // This means codeIn has a single transition from 1 to 0
    wire one_to_zero_transition;
    assign one_to_zero_transition = ((~codeIn) & ((~codeIn) + 1'b1)) == 0;

    assign isThermometer = zero_to_one_transition || one_to_zero_transition;

endmodule
