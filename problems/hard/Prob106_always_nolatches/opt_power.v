// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire [15:0] scancode,
  output wire        left,
  output wire        down,
  output wire        right,
  output wire        up
);

  wire s15 = scancode[15];
  wire s14 = scancode[14];
  wire s13 = scancode[13];
  wire s12 = scancode[12];
  wire s11 = scancode[11];
  wire s10 = scancode[10];
  wire s9  = scancode[9];
  wire s8  = scancode[8];

  wire l7  = scancode[7];
  wire l6  = scancode[6];
  wire l5  = scancode[5];
  wire l4  = scancode[4];
  wire l3  = scancode[3];
  wire l2  = scancode[2];
  wire l1  = scancode[1];
  wire l0  = scancode[0];

  wire is_e0 =  s15 &  s14 &  s13 & ~s12 & ~s11 & ~s10 & ~s9 & ~s8;

  wire pref_011 = (~l7) & l6 & l5;

  wire mid_101 =  l4 & ~l3 &  l2;  
  wire mid_100 =  l4 & ~l3 & ~l2;  
  wire mid_010 = ~l4 &  l3 & ~l2;  

  wire ls_00 = ~l1 & ~l0;  
  wire ls_01 = ~l1 &  l0;  
  wire ls_10 =  l1 & ~l0;  
  wire ls_11 =  l1 &  l0;  

  assign right = is_e0 & pref_011 & mid_101 & ls_00; 
  assign up    = is_e0 & pref_011 & mid_101 & ls_01; 
  assign down  = is_e0 & pref_011 & mid_100 & ls_10; 
  assign left  = is_e0 & pref_011 & mid_010 & ls_11;
endmodule
