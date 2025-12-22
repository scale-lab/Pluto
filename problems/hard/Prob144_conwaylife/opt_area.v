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

  wire [15:0] row [15:0];
  genvar ur;
  generate
    for (ur = 0; ur < 16; ur = ur + 1) begin : UNPACK
      assign row[ur] = q[{ur[3:0], 4'b0000} +: 16];
    end
  endgenerate

  wire [15:0] rol [15:0], ror [15:0];
  wire [15:0] sTrip [15:0], cTrip [15:0]; 
  wire [15:0] sPair [15:0], cPair [15:0]; 

  genvar hr;
  generate
    for (hr = 0; hr < 16; hr = hr + 1) begin : HROW
      assign rol[hr] = rol1(row[hr]);
      assign ror[hr] = ror1(row[hr]);

      wire [31:0] trip_pack = add3_vec(rol[hr], row[hr], ror[hr]);
      assign sTrip[hr] = trip_pack[15:0];
      assign cTrip[hr] = trip_pack[31:16];

      assign sPair[hr] = rol[hr] ^ ror[hr];
      assign cPair[hr] = rol[hr] & ror[hr];
    end
  endgenerate

  integer r;
  reg [255:0] nxt;

  reg [3:0] rn, rp;
  reg [15:0] sT, cT, sM, cM, sB, cB;
  reg [15:0] sS, cS;                 
  reg [15:0] U_is0, U_ge2, U_is1;  
  reg [15:0] is3, is2;

  always @* begin
    nxt = '0;

    for (r = 0; r < 16; r = r + 1) begin
      rn = (r == 0 ) ? 4'd15 : r - 1;
      rp = (r == 15) ? 4'd0  : r + 1;

      sT = sTrip[rn]; cT = cTrip[rn];    
      sM = sPair[r ]; cM = cPair[r ];    
      sB = sTrip[rp]; cB = cTrip[rp];   

      {cS, sS} = add3_vec(sT, sM, sB);

      U_is0 = ~(cS | cT | cM | cB);
      U_ge2 = ( (cS & cT) | (cS & cM) | (cS & cB)
              | (cT & cM) | (cT & cB) | (cM & cB) );
      U_is1 = ~(U_is0 | U_ge2);

      is3 =  sS & U_is1;
      is2 = ~sS & U_is1;

      nxt[{r[3:0], 4'b0000} +: 16] = is3 | (row[r] & is2);
    end
  end

  always @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= nxt;
  end
endmodule
