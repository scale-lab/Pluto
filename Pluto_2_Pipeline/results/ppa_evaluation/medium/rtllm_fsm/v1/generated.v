module sequence_detector_mealy (
    input  wire IN,
    input  wire CLK,
    input  wire RST,
    output reg  MATCH
);

    // State encoding
    typedef enum logic [2:0] {
        S0 = 3'd0, // initial state, no match yet
        S1 = 3'd1, // detected '1'
        S2 = 3'd2, // detected '10'
        S3 = 3'd3, // detected '100'
        S4 = 3'd4  // detected '1001'
    } state_t;

    state_t current_state, next_state;

    // Next state logic and output logic (Mealy FSM)
    always @(*) begin
        MATCH = 1'b0;
        case (current_state)
            S0: begin
                if (IN)
                    next_state = S1;
                else
                    next_state = S0;
            end
            S1: begin
                if (~IN)
                    next_state = S2;
                else
                    next_state = S1;
            end
            S2: begin
                if (~IN)
                    next_state = S3;
                else
                    next_state = S1;
            end
            S3: begin
                if (IN) begin
                    next_state = S4;
                    MATCH = 1'b0;
                end else
                    next_state = S0;
            end
            S4: begin
                if (IN) begin
                    MATCH = 1'b1; // sequence 10011 matched at last '1'
                    next_state = S1;
                end else begin
                    MATCH = 1'b1; // sequence matched at last '1' of previous sequence
                    next_state = S2;
                end
            end
            default: begin
                next_state = S0;
                MATCH = 1'b0;
            end
        endcase
    end

    // State register update
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            current_state <= S0;
            MATCH <= 1'b0;
        end else begin
            current_state <= next_state;
            // MATCH is combinational output in Mealy FSM, but also reset on RST
            // So MATCH is assigned in combinational block and reset here
            // To avoid mismatch, assign MATCH here only on reset
        end
    end

endmodule
