// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic [31:0] din,
  output logic [5:0]  dout
);

always_comb begin
  if (din == 32'b0)
    dout = 6'd32;
  else begin
    if      (din[0])  dout = 6'd0;
    else if (din[1])  dout = 6'd1;
    else if (din[2])  dout = 6'd2;
    else if (din[3])  dout = 6'd3;
    else if (din[4])  dout = 6'd4;
    else if (din[5])  dout = 6'd5;
    else if (din[6])  dout = 6'd6;
    else if (din[7])  dout = 6'd7;
    else if (din[8])  dout = 6'd8;
    else if (din[9])  dout = 6'd9;
    else if (din[10]) dout = 6'd10;
    else if (din[11]) dout = 6'd11;
    else if (din[12]) dout = 6'd12;
    else if (din[13]) dout = 6'd13;
    else if (din[14]) dout = 6'd14;
    else if (din[15]) dout = 6'd15;
    else if (din[16]) dout = 6'd16;
    else if (din[17]) dout = 6'd17;
    else if (din[18]) dout = 6'd18;
    else if (din[19]) dout = 6'd19;
    else if (din[20]) dout = 6'd20;
    else if (din[21]) dout = 6'd21;
    else if (din[22]) dout = 6'd22;
    else if (din[23]) dout = 6'd23;
    else if (din[24]) dout = 6'd24;
    else if (din[25]) dout = 6'd25;
    else if (din[26]) dout = 6'd26;
    else if (din[27]) dout = 6'd27;
    else if (din[28]) dout = 6'd28;
    else if (din[29]) dout = 6'd29;
    else if (din[30]) dout = 6'd30;
    else  dout = 6'd31;
  end
end

endmodule