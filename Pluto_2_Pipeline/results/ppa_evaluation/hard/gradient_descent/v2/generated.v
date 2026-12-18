module gradient_descent_step #(
    parameter integer DATA_WIDTH = 16,
    parameter integer LR_WIDTH = 8,
    parameter integer FRAC_BITS = 8
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     enable,
    input  wire signed [DATA_WIDTH-1:0] gradient,
    input  wire        [LR_WIDTH-1:0]   learning_rate,
    input  wire signed [DATA_WIDTH-1:0] current_weight,
    output reg  signed [DATA_WIDTH-1:0] updated_weight
);

    localparam integer M = DATA_WIDTH + LR_WIDTH;

    // Stage 1 registers
    reg signed [DATA_WIDTH-1:0] gradient_r;
    reg        [LR_WIDTH-1:0]   learning_rate_r;
    reg signed [DATA_WIDTH-1:0] current_weight_r;

    // Stage 2 registers
    reg signed [M-1:0] product_r;

    // Stage 3 registers
    reg signed [DATA_WIDTH-1:0] scaled_update_r;

    // Pipeline stage 1: latch inputs when enable and not reset
    always @(posedge clk) begin
        if (rst) begin
            gradient_r      <= {DATA_WIDTH{1'b0}};
            learning_rate_r <= {LR_WIDTH{1'b0}};
            current_weight_r <= {DATA_WIDTH{1'b0}};
        end else if (enable) begin
            gradient_r      <= gradient;
            learning_rate_r <= learning_rate;
            current_weight_r <= current_weight;
        end
    end

    // Stage 2: multiply unsigned zero-extended gradient and learning_rate
    // zero-extend gradient and learning_rate to M bits unsigned
    wire [M-1:0] gradient_u = {{(M-DATA_WIDTH){1'b0}}, gradient_r[DATA_WIDTH-1:0]};
    wire [M-1:0] learning_rate_u = {{(M-LR_WIDTH){1'b0}}, learning_rate_r};

    wire [2*M-1:0] mult_full = gradient_u * learning_rate_u;

    // Interpret lower M bits of mult_full as signed two's complement
    // The problem states multiply unsigned zero-extended inputs to M bits,
    // product is M bits signed two's complement.
    // But mult_full is 2*M bits wide, so take lower M bits as product.
    wire signed [M-1:0] product = mult_full[M-1:0];

    always @(posedge clk) begin
        if (rst) begin
            product_r <= {M{1'b0}};
        end else if (enable) begin
            product_r <= product;
        end
    end

    // Stage 3: arithmetic right shift product by FRAC_BITS, keep lowest DATA_WIDTH bits
    // Arithmetic right shift of signed value
    wire signed [M-1:0] shifted = product_r >>> FRAC_BITS;

    // scaled update S is lowest DATA_WIDTH bits of shifted
    wire signed [DATA_WIDTH-1:0] scaled_update = shifted[DATA_WIDTH-1:0];

    always @(posedge clk) begin
        if (rst) begin
            scaled_update_r <= {DATA_WIDTH{1'b0}};
        end else if (enable) begin
            scaled_update_r <= scaled_update;
        end
    end

    // Stage 4: updated_weight = current_weight_r - scaled_update_r
    // Wrap-around arithmetic, no saturation
    wire signed [DATA_WIDTH-1:0] updated = current_weight_r - scaled_update_r;

    always @(posedge clk) begin
        if (rst) begin
            updated_weight <= {DATA_WIDTH{1'b0}};
        end else if (enable) begin
            updated_weight <= updated;
        end
    end

endmodule
