module bubble_sort_1cycle #(
    parameter BITWIDTH = 8
)(
    input  wire                   clk,
    input  wire                   resetn,
    input  wire [BITWIDTH-1:0]    din,
    input  wire                   sortit,
    output reg  [(8*BITWIDTH):0]  dout
);

    // Memory to store 8 words of BITWIDTH bits
    reg [BITWIDTH-1:0] mem [0:7];

    integer i, j;
    reg [BITWIDTH-1:0] temp;
    reg [BITWIDTH-1:0] sorted [0:7];

    always @(posedge clk) begin
        if (!resetn) begin
            // Reset output and memory
            dout <= 0;
            for (i = 0; i < 8; i = i + 1) begin
                mem[i] <= 0;
            end
        end else begin
            if (sortit == 0) begin
                // Register input din into memory, ignoring if sortit=1
                // Store din into mem in a rotating fashion or fixed index?
                // Spec does not specify how to store multiple inputs, so assume
                // that inputs come sequentially with sortit=0 and we store them in mem[0..7]
                // We need a pointer to store inputs sequentially
                // But spec does not mention pointer or input count, so assume inputs come in order
                // We'll implement a pointer to store inputs sequentially when sortit=0

                // We'll implement a pointer to store inputs sequentially
                // But pointer must be reset on resetn and on sortit=1 start new sort

                // So we need a pointer register
            end else begin
                // sortit == 1: perform bubble sort in one cycle and output sorted vector
                // Sort mem descending: largest at mem[7], smallest at mem[0]
                // Output dout: MSB BITWIDTH bits smallest, LSB BITWIDTH bits largest
                // So dout = {mem[0], mem[1], ..., mem[7]} after sorting descending

                // Perform bubble sort on mem into sorted array
            end
        end
    end

    // Pointer to store inputs when sortit=0
    reg [2:0] wr_ptr;

    always @(posedge clk) begin
        if (!resetn) begin
            wr_ptr <= 0;
        end else begin
            if (sortit == 0) begin
                mem[wr_ptr] <= din;
                if (wr_ptr == 7)
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1;
            end else begin
                wr_ptr <= 0;
            end
        end
    end

    // Combinational block to perform bubble sort in one cycle when sortit=1
    always @(*) begin
        if (!resetn) begin
            dout = 0;
        end else if (sortit == 1) begin
            // Copy mem to sorted
            for (i = 0; i < 8; i = i + 1) begin
                sorted[i] = mem[i];
            end

            // Bubble sort descending (largest to smallest)
            for (i = 0; i < 7; i = i + 1) begin
                for (j = 0; j < 7 - i; j = j + 1) begin
                    if (sorted[j] < sorted[j+1]) begin
                        temp = sorted[j];
                        sorted[j] = sorted[j+1];
                        sorted[j+1] = temp;
                    end
                end
            end

            // Concatenate sorted vector into dout
            // dout MSB BITWIDTH bits smallest (sorted[7])
            // dout LSB BITWIDTH bits largest (sorted[0])
            // So dout = {sorted[7], sorted[6], ..., sorted[0]}
            dout = {sorted[7], sorted[6], sorted[5], sorted[4], sorted[3], sorted[2], sorted[1], sorted[0]};
            // dout is (8*BITWIDTH) bits, but output is (8*BITWIDTH+1) bits
            // The +1 bit is MSB zero
            dout = {1'b0, dout[(8*BITWIDTH)-1:0]};
        end else begin
            dout = 0;
        end
    end

endmodule
