module multiplier_calculator #(
    parameter DATA_WIDTH = 16
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     start,
    input  wire [DATA_WIDTH-1:0]   data_in,
    output reg  [2*DATA_WIDTH-1:0] result,
    output reg                      done
);

    localparam IDLE  = 3'd0;
    localparam CALC1 = 3'd1;
    localparam CALC2 = 3'd2;
    localparam CALC3 = 3'd3;
    localparam DONE  = 3'd4;

    reg [2:0] state, next_state;

    // Constants
    localparam [DATA_WIDTH-1:0] CONST1 = 16'h0005; // 5
    localparam [DATA_WIDTH-1:0] CONST2 = 16'h000A; // 10
    localparam [DATA_WIDTH-1:0] CONST3 = 16'h000F; // 15

    // Sequential state transition
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end

    // Next state logic
    always @(*) begin
        case(state)
            IDLE:  next_state = (start) ? CALC1 : IDLE;
            CALC1: next_state = CALC2;
            CALC2: next_state = CALC3;
            CALC3: next_state = DONE;
            DONE:  next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

    // Output and result logic
    always @(posedge clk) begin
        if (rst) begin
            result <= {2*DATA_WIDTH{1'b0}};
            done   <= 1'b0;
        end else begin
            done <= 1'b0;
            case(state)
                IDLE: begin
                    result <= {2*DATA_WIDTH{1'b0}};
                    done   <= 1'b0;
                end
                CALC1: begin
                    // result = data_in * 5
                    result <= data_in * CONST1;
                end
                CALC2: begin
                    // result = previous result + data_in * 10
                    result <= result + (data_in * CONST2);
                end
                CALC3: begin
                    // result = previous result + data_in * 15
                    result <= result + (data_in * CONST3);
                end
                DONE: begin
                    done <= 1'b1;
                end
            endcase
        end
    end

endmodule
