// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// Portions derived from RTLLM, Copyright (c) 2024 Nora Lu
//
// This file contains code under multiple licenses:
// - BSD-style license (see LICENSE file)
// - MIT License for RTLLM-derived portions (see LICENSE file)
module mux2(input wire in0, input wire in1, input wire sel, output wire out);
  assign out = sel ? in1 : in0;
endmodule

module unopt_model (
  input  wire [7:0] in,
  input  wire [2:0] ctrl,  
  output wire [7:0] out
);
  wire [7:0] s4; 
  wire [7:0] s2; 
  genvar i;

  generate
    for (i=0; i<8; i=i+1) begin : g_s4
      mux2 u_m4 (
        .in0(in[i]),
        .in1((i+4<8) ? in[i+4] : 1'b0), 
        .sel(ctrl[2]),
        .out(s4[i])
      );
    end
  endgenerate

  generate
    for (i=0; i<8; i=i+1) begin : g_s2
      mux2 u_m2 (
        .in0(s4[i]),
        .in1((i+2<8) ? s4[i+2] : 1'b0),
        .sel(ctrl[1]),
        .out(s2[i])
      );
    end
  endgenerate

  generate
    for (i=0; i<8; i=i+1) begin : g_s1
      mux2 u_m1 (
        .in0(s2[i]),
        .in1((i+1<8) ? s2[i+1] : 1'b0),
        .sel(ctrl[0]),
        .out(out[i])
      );
    end
  endgenerate
endmodule
