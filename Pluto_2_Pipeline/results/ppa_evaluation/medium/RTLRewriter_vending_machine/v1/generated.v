module vending_machine (
    input wire clk,
    input wire reset,
    input wire condition,
    input wire sel,
    input wire [63:0] discountA,
    input wire [63:0] discountB,
    input wire [63:0] discountC,
    input wire [63:0] discountD,
    output reg [63:0] total_discount,
    output reg sell_signal
);

    typedef enum logic [2:0] {
        S0 = 3'd0,
        S1 = 3'd1,
        S2 = 3'd2,
        S5 = 3'd5
    } state_t;

    state_t current_state, next_state;

    // State transition logic
    always @(*) begin
        case (current_state)
            S0: begin
                if (condition)
                    next_state = S1;
                else
                    next_state = S2;
            end
            S1: begin
                if (condition)
                    next_state = S5;
                else
                    next_state = S0;
            end
            S2: begin
                if (condition)
                    next_state = S5;
                else
                    next_state = S0;
            end
            S5: begin
                if (condition)
                    next_state = S0;
                else
                    next_state = S1;
            end
            default: next_state = S0;
        endcase
    end

    // State register update
    always @(posedge clk) begin
        if (reset)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // Output logic
    always @(*) begin
        // Default outputs
        sell_signal = 1'b0;
        total_discount = 64'd0;

        case (current_state)
            S0: begin
                sell_signal = 1'b1;
            end
            S1: begin
                sell_signal = 1'b1;
            end
            S2: begin
                sell_signal = 1'b0;
            end
            S5: begin
                sell_signal = 1'b0;
            end
        endcase

        // Calculate total_discount based on sel
        if (sel)
            total_discount = discountA + discountB;
        else
            total_discount = discountC + discountD;
    end

endmodule
