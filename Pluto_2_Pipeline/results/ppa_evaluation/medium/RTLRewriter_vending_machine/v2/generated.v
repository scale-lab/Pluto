module vending_machine #(
    parameter DATA_WIDTH = 64,
    parameter K = 16
)(
    input  wire                         clk,
    input  wire                         reset,
    input  wire                         condition,
    input  wire                         sel,
    input  wire [K*DATA_WIDTH-1:0]     discountA,
    input  wire [K*DATA_WIDTH-1:0]     discountB,
    input  wire [K*DATA_WIDTH-1:0]     discountC,
    input  wire [K*DATA_WIDTH-1:0]     discountD,
    output reg  [K*DATA_WIDTH-1:0]     total_discount,
    output wire                        sell_signal
);

    // State encoding
    localparam [3:0]
        S0  = 4'd0,
        S1  = 4'd1,
        S2  = 4'd2,
        S3  = 4'd3,
        S4  = 4'd4,
        S5  = 4'd5,
        S6  = 4'd6,
        S7  = 4'd7,
        S8  = 4'd8,
        S9  = 4'd9,
        S10 = 4'd10;

    reg [3:0] state, next_state;

    // State transition logic
    always @(*) begin
        case (state)
            S0:  next_state = (condition == 1'b0) ? S1  : S2;
            S1:  next_state = (condition == 1'b0) ? S3  : S5;
            S2:  next_state = (condition == 1'b0) ? S5  : S4;
            S3:  next_state = (condition == 1'b0) ? S1  : S6;
            S4:  next_state = (condition == 1'b0) ? S5  : S2;
            S5:  next_state = (condition == 1'b0) ? S4  : S3;
            S6:  next_state = (condition == 1'b0) ? S5  : S6;
            S7:  next_state = (condition == 1'b0) ? S9  : S4;
            S8:  next_state = (condition == 1'b0) ? S10 : S6;
            S9:  next_state = (condition == 1'b0) ? S2  : S0;
            S10: next_state = (condition == 1'b0) ? S0  : S5;
            default: next_state = S0;
        endcase
    end

    // State register with asynchronous reset
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S0;
        else
            state <= next_state;
    end

    // sell_signal combinational logic
    assign sell_signal = (reset) ? 1'b1 : (
        (state == S0)  ? 1'b1 :
        (state == S1)  ? 1'b1 :
        (state == S2)  ? 1'b0 :
        (state == S3)  ? 1'b1 :
        (state == S4)  ? 1'b0 :
        (state == S5)  ? 1'b0 :
        (state == S6)  ? 1'b0 :
        (state == S7)  ? 1'b0 :
        (state == S8)  ? 1'b1 :
        (state == S9)  ? 1'b0 :
        (state == S10) ? 1'b1 :
        1'b0
    );

    // Discount calculation combinational logic
    wire [K*DATA_WIDTH:0] sum_ab; // one bit wider for sum
    wire [K*DATA_WIDTH:0] sum_cd;

    assign sum_ab = {1'b0, discountA} + {1'b0, discountB};
    assign sum_cd = {1'b0, discountC} + {1'b0, discountD};

    always @(*) begin
        if (sel)
            total_discount = sum_ab[K*DATA_WIDTH-1:0];
        else
            total_discount = sum_cd[K*DATA_WIDTH-1:0];
    end

endmodule
