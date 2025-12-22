// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire      CLK,
    input  wire      RST,           
    output wire [5:0] Hours,       
    output reg  [5:0] Mins,
    output reg  [5:0] Secs
);
    reg [4:0] hours5;

    wire sec_term = (Secs  == 6'd59);
    wire min_term = (Mins  == 6'd59);
    wire hr_term  = (hours5== 5'd23);

    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            Secs   <= 6'd0;
            Mins   <= 6'd0;
            hours5 <= 5'd0;
        end else begin
            Secs <= sec_term ? 6'd0 : (Secs + 6'd1);

            if (sec_term) begin
                Mins <= min_term ? 6'd0 : (Mins + 6'd1);

                if (min_term) begin
                    hours5 <= hr_term ? 5'd0 : (hours5 + 5'd1);
                end
            end
        end
    end

    assign Hours = {1'b0, hours5};

endmodule
