module popcount #(
    parameter int DATA_WIDTH = 16
) (
    input  logic [DATA_WIDTH-1:0] din,
    output logic [$clog2(DATA_WIDTH+1)-1:0] dout
);

    // Count the number of bits equal to 1 in din
    // Use a reduction operator and sum bits
    // Since din is logic, only bits equal to 1 count

    // Use a for loop to sum bits combinationally
    integer i;
    logic [$clog2(DATA_WIDTH+1)-1:0] count;

    always_comb begin
        count = '0;
        for (i = 0; i < DATA_WIDTH; i++) begin
            if (din[i] === 1'b1)
                count = count + 1;
        end
    end

    assign dout = count;

endmodule
