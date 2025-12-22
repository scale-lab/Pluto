// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input         clk,
  input         load,
  input  [255:0] data,
  output reg [255:0] q
);
  function automatic [7:0] idx(input [3:0] r, input [3:0] c);
    idx = {r, c};
  endfunction

  function automatic [15:0] rol1(input [15:0] x); rol1 = {x[14:0], x[15]}; endfunction
  function automatic [15:0] ror1(input [15:0] x); ror1 = {x[0],   x[15:1]}; endfunction


  function automatic [31:0] add3_vec(input [15:0] a, input [15:0] b, input [15:0] c);
    add3_vec[15:0]  = a ^ b ^ c;                       
    add3_vec[31:16] = (a & b) | (a & c) | (b & c);    
  endfunction

  integer r;
  reg [255:0] nxt;

  reg [3:0] rn, rp;
  reg [15:0] ru, r0, rd;
  reg [15:0] ru_l, ru_c, ru_r;
  reg [15:0] r0_l,        r0_r;
  reg [15:0] rd_l, rd_c, rd_r;

  reg [15:0] sT, cT, sM, cM, sB, cB, sS, cS;
  reg [15:0] U_is0, U_ge2, U_is1;  
  reg [15:0] is3, is2;          
  always @* begin
    nxt = '0;

    for (r = 0; r < 16; r = r + 1) begin
      rn = (r == 0 ) ? 4'd15 : r - 1;
      rp = (r == 15) ? 4'd0  : r + 1;

      ru = q[{rn,4'b0000} +: 16];
      r0 = q[{r ,4'b0000} +: 16];
      rd = q[{rp,4'b0000} +: 16];

      ru_l = rol1(ru);  ru_c = ru;      ru_r = ror1(ru);
                         r0_l = rol1(r0);         r0_r = ror1(r0);
      rd_l = rol1(rd);  rd_c = rd;      rd_r = ror1(rd);

      {cT, sT} = add3_vec(ru_l, ru_c, ru_r);   
      sM       = (r0_l ^ r0_r);               
      cM       = (r0_l & r0_r);
      {cB, sB} = add3_vec(rd_l, rd_c, rd_r);

      {cS, sS} = add3_vec(sT, sM, sB);

      U_is0 = ~(cS | cT | cM | cB);
      U_ge2 = ( (cS & cT) | (cS & cM) | (cS & cB)
              | (cT & cM) | (cT & cB) | (cM & cB) );
      U_is1 = ~(U_is0 | U_ge2);

      is3 =  sS & U_is1;
      is2 = ~sS & U_is1;

      nxt[{r[3:0],4'b0000} +: 16] = is3 | (r0 & is2);
    end
  end


  always @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= nxt;
  end
endmodule
