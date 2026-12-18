module dot_product_4x4 #(
    parameter W = 16
)(
    input  wire              clk,
    input  wire              rst,
    input  wire              start,
    input  wire [W-1:0]      A1,
    input  wire [W-1:0]      A2,
    input  wire [W-1:0]      A3,
    input  wire [W-1:0]      A4,
    input  wire [W-1:0]      B1,
    input  wire [W-1:0]      B2,
    input  wire [W-1:0]      B3,
    input  wire [W-1:0]      B4,
    output reg  [(2*W)+1:0]  Z,
    output reg               done
);

    // States for FSM
    localparam IDLE = 1'b0;
    localparam BUSY = 1'b1;

    reg state, next_state;

    // Registers to hold operands sampled at start
    reg [W-1:0] A1_r, A2_r, A3_r, A4_r;
    reg [W-1:0] B1_r, B2_r, B3_r, B4_r;

    // Registers for partial products and accumulation
    reg [(2*W)-1:0] p1, p2, p3, p4;
    reg [(2*W)+1:0] sum1, sum2, sum3, sum4;

    // Computation pipeline registers
    reg [1:0] cycle_count;

    // FSM sequential logic
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            Z <= 0;
            done <= 0;
            cycle_count <= 0;
            A1_r <= 0; A2_r <= 0; A3_r <= 0; A4_r <= 0;
            B1_r <= 0; B2_r <= 0; B3_r <= 0; B4_r <= 0;
            p1 <= 0; p2 <= 0; p3 <= 0; p4 <= 0;
            sum1 <= 0; sum2 <= 0; sum3 <= 0; sum4 <= 0;
        end else begin
            state <= next_state;

            case(state)
                IDLE: begin
                    done <= 0;
                    if (start) begin
                        // Sample inputs
                        A1_r <= A1;
                        A2_r <= A2;
                        A3_r <= A3;
                        A4_r <= A4;
                        B1_r <= B1;
                        B2_r <= B2;
                        B3_r <= B3;
                        B4_r <= B4;
                        cycle_count <= 0;
                    end
                end
                BUSY: begin
                    cycle_count <= cycle_count + 1;

                    case(cycle_count)
                        0: begin
                            // Compute products
                            p1 <= A1_r * B1_r;
                            p2 <= A2_r * B2_r;
                            p3 <= A3_r * B3_r;
                            p4 <= A4_r * B4_r;
                        end
                        1: begin
                            // Partial sums
                            sum1 <= p1 + p2;
                            sum2 <= p3 + p4;
                        end
                        2: begin
                            sum3 <= sum1 + sum2;
                        end
                        3: begin
                            Z <= sum3;
                            done <= 1;
                        end
                        default: begin
                            done <= 0;
                        end
                    endcase
                end
            endcase
        end
    end

    // FSM combinational logic
    always @(*) begin
        case(state)
            IDLE: begin
                if (start)
                    next_state = BUSY;
                else
                    next_state = IDLE;
            end
            BUSY: begin
                if (cycle_count == 3)
                    next_state = IDLE;
                else
                    next_state = BUSY;
            end
            default: next_state = IDLE;
        endcase
    end

endmodule
