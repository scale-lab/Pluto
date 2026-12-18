module calc_fsm (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,
    input  wire [15:0] data_in,
    output reg  [31:0] result,
    output reg         done
);

    typedef enum logic [2:0] {
        IDLE  = 3'd0,
        CALC1 = 3'd1,
        CALC2 = 3'd2,
        CALC3 = 3'd3,
        DONE  = 3'd4
    } state_t;

    state_t state, next_state;

    // State transition
    always_ff @(posedge clk) begin
        if (rst) begin
            state  <= IDLE;
            result <= 32'd0;
            done   <= 1'b0;
        end else begin
            state <= next_state;
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        // Start calculation sequence
                        // result updated in CALC1 state
                    end
                end
                CALC1: begin
                    // result = data_in * 5
                    result <= data_in * 5;
                end
                CALC2: begin
                    // result += data_in * 10
                    result <= result + (data_in * 10);
                end
                CALC3: begin
                    // result += data_in * 15
                    result <= result + (data_in * 15);
                end
                DONE: begin
                    done <= 1'b1;
                    // result holds final value
                end
                default: ;
            endcase
        end
    end

    // Next state logic
    always_comb begin
        next_state = state;
        case (state)
            IDLE:  next_state = (start) ? CALC1 : IDLE;
            CALC1: next_state = CALC2;
            CALC2: next_state = CALC3;
            CALC3: next_state = DONE;
            DONE:  next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

endmodule
