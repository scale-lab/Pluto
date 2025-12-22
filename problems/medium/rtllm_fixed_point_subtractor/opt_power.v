// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter Q = 15,
    parameter N = 32
)(
    input [N-1:0] a,
    input [N-1:0] b,
    output [N-1:0] c
);

wire same_sign;
wire a_larger_mag;
wire [N-2:0] mag_a, mag_b;
wire [N-2:0] sub_result;
wire [N-2:0] add_result;

assign same_sign = (a[N-1] == b[N-1]);
assign mag_a = a[N-2:0];
assign mag_b = b[N-2:0];
assign a_larger_mag = (mag_a > mag_b);
assign sub_result = mag_a - mag_b;
assign add_result = mag_a + mag_b;

reg [N-1:0] res;
assign c = res;

always @(*) begin
    if (same_sign) begin
        res[N-2:0] = sub_result;
        res[N-1] = a[N-1];
    end else if (~a[N-1] & b[N-1]) begin  
        if (a_larger_mag) begin
            res[N-2:0] = add_result;
            res[N-1] = 1'b0;
        end else begin
            res[N-2:0] = add_result;
            res[N-1] = (add_result == {(N-1){1'b0}}) ? 1'b0 : 1'b1;
        end
    end else begin  
        if (a_larger_mag) begin
            res[N-2:0] = add_result;
            res[N-1] = (add_result == {(N-1){1'b0}}) ? 1'b0 : 1'b1;
        end else begin
            res[N-2:0] = add_result;
            res[N-1] = 1'b0;
        end
    end
end

endmodule