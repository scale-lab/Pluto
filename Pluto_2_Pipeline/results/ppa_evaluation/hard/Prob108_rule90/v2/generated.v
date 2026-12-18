module rule90_512 (
    input clk,
    input load,
    input [511:0] data,
    output reg [511:0] q
);

    always @(posedge clk) begin
        if (load) begin
            q <= data;
        end else begin
            q <= {
                q[510] ^ 1'b0,                  // q[511] next state: left neighbor q[510], right neighbor 0
                q[509:0] ^ q[511:1],            // q[510:1] next state: left neighbor q[509:0], right neighbor q[511:1]
                1'b0 ^ q[0]                    // q[0] next state: left neighbor 0, right neighbor q[1]
            };
        end
    end

endmodule
