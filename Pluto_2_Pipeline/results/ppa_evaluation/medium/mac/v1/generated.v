module dot_product_4x4 #(parameter W = 8) (
    input clk,
    input rst,
    input start,
    input [W-1:0] A1, A2, A3, A4,
    input [W-1:0] B1, B2, B3, B4,
    output reg [2*W+1:0] Z,
    output reg done
);

    // States for FSM
    localparam IDLE = 2'b00;
    localparam CALC = 2'b01;
    localparam DONE = 2'b10;

    reg [1:0] state, next_state;

    reg [2*W-1:0] p1, p2, p3, p4;
    reg [2*W+1:0] acc;

    // Sequential state update
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            acc <= 0;
            Z <= 0;
            done <= 0;
            p1 <= 0;
            p2 <= 0;
            p3 <= 0;
            p4 <= 0;
        end else begin
            state <= next_state;
            done <= 0; // default done low

            case(state)
                IDLE: begin
                    acc <= 0;
                    Z <= 0;
                    if (start) begin
                        // Compute products combinationally and store
                        p1 <= A1 * B1;
                        p2 <= A2 * B2;
                        p3 <= A3 * B3;
                        p4 <= A4 * B4;
                    end
                end
                CALC: begin
                    // Sum the products
                    acc <= p1 + p2 + p3 + p4;
                end
                DONE: begin
                    Z <= acc;
                    done <= 1'b1;
                end
            endcase
        end
    end

    // Next state logic
    always @(*) begin
        case(state)
            IDLE: next_state = start ? CALC : IDLE;
            CALC: next_state = DONE;
            DONE: next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

endmodule
