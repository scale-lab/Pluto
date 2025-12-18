module opt_model(
    input clk,
    input reset,
    input condition,
    input sel,
    input  [K*DATA_WIDTH-1:0] discountA,
    input  [K*DATA_WIDTH-1:0] discountB,
    input  [K*DATA_WIDTH-1:0] discountC,
    input  [K*DATA_WIDTH-1:0] discountD,
    output  [K*DATA_WIDTH-1:0] total_discount,
    output  sell_signal
 );