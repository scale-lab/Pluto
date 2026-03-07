// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic clk,
  input  logic resetn,
  output logic div2,
  output logic div4,
  output logic div6
);

  logic [1:0] s2;
  logic [3:0] s4;
  logic [5:0] s6;
  logic       started2, started4, started6;

  always_ff @(posedge clk) begin
      if (!resetn) begin
          s2       <= 2'b10;
          s4       <= 4'b1100;
          s6       <= 6'b111000;
          started2 <= 1'b0;
          started4 <= 1'b0;
          started6 <= 1'b0;
      end else begin
          s2       <= {s2[0],   s2[1]};
          s4       <= {s4[2:0], s4[3]};
          s6       <= {s6[4:0], s6[5]};
          started2 <= 1'b1;
          started4 <= 1'b1;
          started6 <= 1'b1;
      end
  end

  assign div2 = s2[0] & started2;
  assign div4 = s4[0] & started4;
  assign div6 = s6[0] & started6;

endmodule