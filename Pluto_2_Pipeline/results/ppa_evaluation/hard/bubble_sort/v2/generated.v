module bubble_sort_8words #(
    parameter BITWIDTH = 3
) (
    input  wire [BITWIDTH-1:0] din,
    input  wire                sortit,
    input  wire                clk,
    input  wire                resetn,
    output reg  [(8*BITWIDTH):0] dout
);

    // Storage for 8 words
    reg [BITWIDTH-1:0] mem [0:7];
    reg [2:0] write_idx; // 3 bits to count 0..7

    integer i, j;

    // Temporary array for sorting
    reg [BITWIDTH-1:0] sort_arr [0:7];
    reg [BITWIDTH-1:0] tmp;

    always @(posedge clk) begin
        if (!resetn) begin
            // synchronous active low reset
            write_idx <= 3'd0;
            dout <= {(8*BITWIDTH+1){1'b0}};
            for (i=0; i<8; i=i+1) begin
                mem[i] <= {BITWIDTH{1'b0}};
            end
        end else begin
            if (!sortit) begin
                // capture mode
                mem[write_idx] <= din;
                write_idx <= (write_idx == 3'd7) ? 3'd0 : write_idx + 3'd1;
                dout <= {(8*BITWIDTH+1){1'b0}};
            end else begin
                // sort mode
                // copy mem to sort_arr
                for (i=0; i<8; i=i+1) begin
                    sort_arr[i] = mem[i];
                end

                // bubble sort descending (largest first)
                for (i=0; i<7; i=i+1) begin
                    for (j=0; j<7-i; j=j+1) begin
                        if (sort_arr[j] < sort_arr[j+1]) begin
                            tmp = sort_arr[j];
                            sort_arr[j] = sort_arr[j+1];
                            sort_arr[j+1] = tmp;
                        end
                    end
                end

                // write back sorted array to mem
                for (i=0; i<8; i=i+1) begin
                    mem[i] <= sort_arr[i];
                end

                // pack output:
                // dout[BITWIDTH*0 +: BITWIDTH] = largest (sort_arr[0])
                // ...
                // dout[BITWIDTH*7 +: BITWIDTH] = smallest (sort_arr[7])
                // dout[8*BITWIDTH] = 0
                dout[(8*BITWIDTH)] <= 1'b0;
                for (i=0; i<8; i=i+1) begin
                    dout[i*BITWIDTH +: BITWIDTH] <= sort_arr[i];
                end
            end
        end
    end

endmodule
