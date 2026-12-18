module elevator_controller (
    input wire clk,
    input wire reset,
    input wire up_request,
    input wire down_request,
    output reg [1:0] state
);

    // State encoding
    localparam IDLE       = 2'b00;
    localparam MOVING_UP  = 2'b01;
    localparam MOVING_DOWN= 2'b10;

    // Next state logic
    reg [1:0] next_state;

    always @(*) begin
        case (state)
            IDLE: begin
                if (up_request)
                    next_state = MOVING_UP;
                else if (down_request)
                    next_state = MOVING_DOWN;
                else
                    next_state = IDLE;
            end
            MOVING_UP: begin
                next_state = MOVING_UP;
            end
            MOVING_DOWN: begin
                next_state = MOVING_DOWN;
            end
            default: next_state = IDLE;
        endcase
    end

    // State register with asynchronous reset
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

endmodule
