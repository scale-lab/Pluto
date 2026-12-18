module seq_detect_10011_mealy (
    input  wire IN,
    input  wire CLK,
    input  wire RST,
    output wire MATCH
);

    // State encoding
    typedef enum logic [2:0] {
        s0 = 3'd0,
        s1 = 3'd1,
        s2 = 3'd2,
        s3 = 3'd3,
        s4 = 3'd4,
        s5 = 3'd5
    } state_t;

    state_t state, next_state;

    // State register with asynchronous active-high reset
    always_ff @(posedge CLK or posedge RST) begin
        if (RST)
            state <= s0;
        else
            state <= next_state;
    end

    // Next state logic
    always_comb begin
        case (state)
            s0: next_state = (IN == 1'b0) ? s0 : s1;
            s1: next_state = (IN == 1'b0) ? s2 : s1;
            s2: next_state = (IN == 1'b0) ? s3 : s1;
            s3: next_state = (IN == 1'b0) ? s0 : s4;
            s4: next_state = (IN == 1'b0) ? s2 : s5;
            s5: next_state = (IN == 1'b0) ? s2 : s1;
            default: next_state = s0;
        endcase
    end

    // MATCH output combinational logic
    assign MATCH = (state == s4) && (IN == 1'b1);

endmodule
