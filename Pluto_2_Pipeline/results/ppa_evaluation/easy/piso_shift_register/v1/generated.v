module lsb_shifter #(
    parameter WIDTH = 8
)(
    input clk,
    input resetn,
    input [WIDTH-1:0] din,
    input din_en,
    output reg dout
);

    reg [WIDTH-1:0] shift_reg;
    reg [clog2(WIDTH+1)-1:0] bit_count; // to count how many bits shifted

    // Function to calculate clog2
    function integer clog2;
        input integer value;
        integer i;
        begin
            clog2 = 0;
            for (i = value-1; i > 0; i = i >> 1)
                clog2 = clog2 + 1;
        end
    endfunction

    wire shifting_done = (bit_count == WIDTH);

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            shift_reg <= {WIDTH{1'b0}};
            bit_count <= 0;
            dout <= 1'b0;
        end else begin
            if (din_en) begin
                shift_reg <= din;
                bit_count <= 0;
                dout <= din[0];
            end else if (!shifting_done) begin
                shift_reg <= shift_reg >> 1;
                bit_count <= bit_count + 1;
                dout <= shift_reg[1];
            end else begin
                dout <= 1'b0;
            end
        end
    end

endmodule
