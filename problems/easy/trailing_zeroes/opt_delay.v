// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 32
) (
  input  [DATA_WIDTH-1:0] din,
  output logic [$clog2(DATA_WIDTH):0] dout
);

  logic [DATA_WIDTH-1:0] masked_bits;
  
  assign masked_bits = din & (-din);
  
  always_comb begin
    dout = DATA_WIDTH;
    

    case (masked_bits)
      32'h00000001: dout = 0;
      32'h00000002: dout = 1;
      32'h00000004: dout = 2;
      32'h00000008: dout = 3;
      32'h00000010: dout = 4;
      32'h00000020: dout = 5;
      32'h00000040: dout = 6;
      32'h00000080: dout = 7;
      32'h00000100: dout = 8;
      32'h00000200: dout = 9;
      32'h00000400: dout = 10;
      32'h00000800: dout = 11;
      32'h00001000: dout = 12;
      32'h00002000: dout = 13;
      32'h00004000: dout = 14;
      32'h00008000: dout = 15;
      32'h00010000: dout = 16;
      32'h00020000: dout = 17;
      32'h00040000: dout = 18;
      32'h00080000: dout = 19;
      32'h00100000: dout = 20;
      32'h00200000: dout = 21;
      32'h00400000: dout = 22;
      32'h00800000: dout = 23;
      32'h01000000: dout = 24;
      32'h02000000: dout = 25;
      32'h04000000: dout = 26;
      32'h08000000: dout = 27;
      32'h10000000: dout = 28;
      32'h20000000: dout = 29;
      32'h40000000: dout = 30;
      32'h80000000: dout = 31;
      default: dout = DATA_WIDTH; 
    endcase
  end

endmodule