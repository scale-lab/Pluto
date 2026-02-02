module unopt_model #(
    parameter int DATA_WIDTH = 32
) (
    input  wire                   clk,
    input  wire                   resetn,
    output logic [DATA_WIDTH-1:0] out,
    output logic                  valid
);
    logic [DATA_WIDTH-1:0] a;
    wire  [DATA_WIDTH-1:0] next;

    assign next = a + out;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            a     <= '0;
            out   <= {{(DATA_WIDTH-1){1'b0}}, 1'b1};
            valid <= 1'b0;
        end else begin
            a     <= out;
            out   <= next;
            valid <= 1'b1;   
        end
    end
endmodule
