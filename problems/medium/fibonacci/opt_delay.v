// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input signed [7:0] in_0,
    output reg signed [15:0] out
);
    always @(*) begin
        out = 0;
        if (in_0[7]) begin
            out = 0;
        end else begin
            case (in_0[7:4])
                4'h0: begin
                    case (in_0[3:0])
                        4'h0: out = 0;
                        4'h1: out = 1;
                        4'h2: out = 1;
                        4'h3: out = 2;
                        4'h4: out = 3;
                        4'h5: out = 5;
                        4'h6: out = 8;
                        4'h7: out = 13;
                        4'h8: out = 21;
                        4'h9: out = 34;
                        4'hA: out = 55;
                        4'hB: out = 89;
                        4'hC: out = 144;
                        4'hD: out = 233;
                        4'hE: out = 377;
                        4'hF: out = 610;
                    endcase
                end
                4'h1: begin
                    case (in_0[3:0])
                        4'h0: out = 987;
                        4'h1: out = 1597;
                        4'h2: out = 2584;
                        4'h3: out = 4181;
                        4'h4: out = 6765;
                        4'h5: out = 10946;
                        4'h6: out = 17711;
                        4'h7: out = 28657;
                        4'h8: out = -19168;
                        4'h9: out = 9489;
                        4'hA: out = -9679;
                        4'hB: out = -190;
                        4'hC: out = -9869;
                        4'hD: out = -10059;
                        4'hE: out = -19928;
                        4'hF: out = -29987;
                    endcase
                end
                4'h2: begin
                    case (in_0[3:0])
                        4'h0: out = 15621;
                        4'h1: out = -14366;
                        4'h2: out = 1255;
                        4'h3: out = -13111;
                        4'h4: out = -11856;
                        4'h5: out = -24967;
                        4'h6: out = 28713;
                        4'h7: out = 3746;
                        4'h8: out = 32459;
                        4'h9: out = -29331;
                        4'hA: out = 3128;
                        4'hB: out = -26203;
                        4'hC: out = -23075;
                        4'hD: out = 16258;
                        4'hE: out = -6817;
                        4'hF: out = 9441;
                    endcase
                end
                4'h3: begin
                    case (in_0[3:0])
                        4'h0: out = 2624;
                        4'h1: out = 12065;
                        4'h2: out = 14689;
                        4'h3: out = 26754;
                        4'h4: out = -24093;
                        4'h5: out = 2661;
                        4'h6: out = -21432;
                        4'h7: out = -18771;
                        4'h8: out = 25333;
                        4'h9: out = 6562;
                        4'hA: out = 31895;
                        4'hB: out = -27079;
                        4'hC: out = 4816;
                        4'hD: out = -22263;
                        4'hE: out = -17447;
                        4'hF: out = 25826;
                    endcase
                end
                4'h4: begin
                    case (in_0[3:0])
                        4'h0: out = 8379;
                        4'h1: out = -31331;
                        4'h2: out = -22952;
                        4'h3: out = 11253;
                        4'h4: out = -11699;
                        4'h5: out = -446;
                        4'h6: out = -12145;
                        4'h7: out = -12591;
                        4'h8: out = -24736;
                        4'h9: out = 28209;
                        4'hA: out = 3473;
                        4'hB: out = 31682;
                        4'hC: out = -30381;
                        4'hD: out = 1301;
                        4'hE: out = -29080;
                        4'hF: out = -27779;
                    endcase
                end
                4'h5: begin
                    case (in_0[3:0])
                        4'h0: out = 8677;
                        4'h1: out = -19102;
                        4'h2: out = -10425;
                        4'h3: out = -29527;
                        4'h4: out = 25584;
                        4'h5: out = -3943;
                        4'h6: out = 21641;
                        4'h7: out = 17698;
                        4'h8: out = -26197;
                        4'h9: out = -8499;
                        4'hA: out = 30840;
                        4'hB: out = 22341;
                        4'hC: out = -12355;
                        4'hD: out = 9986;
                        4'hE: out = -2369;
                        4'hF: out = 7617;
                    endcase
                end
                4'h6: begin
                    case (in_0[3:0])
                        4'h0: out = 5248;
                        4'h1: out = 12865;
                        4'h2: out = 18113;
                        4'h3: out = 30978;
                        4'h4: out = -16445;
                        4'h5: out = 14533;
                        4'h6: out = -1912;
                        4'h7: out = 12621;
                        4'h8: out = 10709;
                        4'h9: out = 23330;
                        4'hA: out = -31497;
                        4'hB: out = -8167;
                        4'hC: out = 25872;
                        4'hD: out = 17705;
                        4'hE: out = -21959;
                        4'hF: out = -4254;
                    endcase
                end
                4'h7: begin
                    case (in_0[3:0])
                        4'h0: out = -26213;
                        4'h1: out = -30467;
                        4'h2: out = 8856;
                        4'h3: out = -21611;
                        4'h4: out = -12755;
                        4'h5: out = 31170;
                        4'h6: out = 18415;
                        4'h7: out = -15951;
                        4'h8: out = 2464;
                        4'h9: out = -13487;
                        4'hA: out = -11023;
                        4'hB: out = -24510;
                        4'hC: out = 30003;
                        4'hD: out = 5493;
                        4'hE: out = -30040;
                        4'hF: out = -24547;
                    endcase
                end
                default: out = 0;
            endcase
        end
    end
endmodule
