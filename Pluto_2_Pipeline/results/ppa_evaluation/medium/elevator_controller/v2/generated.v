module elevator_controller (
    input  wire clk,
    input  wire reset,
    input  wire up_request,
    input  wire down_request,
    output reg  [1:0] state
);

// State parameters (3-bit)
localparam [2:0]
    IDLE        = 3'b001,
    MOVING_UP   = 3'b010,
    MOVING_DOWN = 3'b100;

// Internal state register (3-bit)
reg [2:0] current_state, next_state;

// State output encoding
localparam [1:0]
    S_IDLE        = 2'b00,
    S_MOVING_UP   = 2'b01,
    S_MOVING_DOWN = 2'b10;

// State register with asynchronous active-high reset
always @(posedge clk or posedge reset) begin
    if (reset)
        current_state <= IDLE;
    else
        current_state <= next_state;
end

// Next state logic
always @(*) begin
    case (current_state)
        IDLE: begin
            if (up_request)
                next_state = MOVING_UP;
            else if (down_request)
                next_state = MOVING_DOWN;
            else
                next_state = IDLE;
        end
        MOVING_UP: begin
            if (up_request)
                next_state = MOVING_UP;
            else
                next_state = IDLE;
        end
        MOVING_DOWN: begin
            if (down_request)
                next_state = MOVING_DOWN;
            else
                next_state = IDLE;
        end
        default: next_state = IDLE;
    endcase
end

// Output state encoding
always @(*) begin
    case (current_state)
        IDLE:        state = S_IDLE;
        MOVING_UP:   state = S_MOVING_UP;
        MOVING_DOWN: state = S_MOVING_DOWN;
        default:     state = S_IDLE;
    endcase
end

endmodule
