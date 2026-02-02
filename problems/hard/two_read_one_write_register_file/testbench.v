// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  clk,
    output reg resetn,
    output reg [15:0] din,
    output reg [4:0]  wad1,
    output reg [4:0]  rad1, rad2,
    output reg        wen1, ren1, ren2,

    output reg        dir_valid,
    output reg [3:0]  dir_id
);

    integer cyc;

    initial begin
        resetn = 0;
        din = 0;
        wad1 = 0;
        rad1 = 0;
        rad2 = 0;
        wen1 = 0;
        ren1 = 0;
        ren2 = 0;

        dir_valid = 0;
        dir_id = 0;

        cyc = 0;

        #15 resetn = 1; 
    end

    always @(posedge clk) begin
        cyc <= cyc + 1;

        dir_valid <= 1'b0;
        dir_id <= 4'd0;

        if (resetn && (cyc >= 2) && (cyc <= 6)) begin
            dir_valid <= 1'b1;

            din <= 16'h1234;

            case (cyc)
                2: begin
                    dir_id <= 4'd0;
                    wad1 <= 5'd7;  rad1 <= 5'd7;  rad2 <= 5'd7;
                    wen1 <= 1'b0;  ren1 <= 1'b0;  ren2 <= 1'b0;
                end

                3: begin
                    dir_id <= 4'd1;
                    wad1 <= 5'd9; 
                    rad1 <= 5'd12; rad2 <= 5'd12;
                    wen1 <= 1'b0;  ren1 <= 1'b1;  ren2 <= 1'b1;
                end

                4: begin
                    dir_id <= 4'd2;
                    wad1 <= 5'd20; rad1 <= 5'd20; rad2 <= 5'd3;
                    wen1 <= 1'b1;  ren1 <= 1'b1;  ren2 <= 1'b0;
                end

                5: begin
                    dir_id <= 4'd3;
                    wad1 <= 5'd4;  rad1 <= 5'd1;  rad2 <= 5'd4;
                    wen1 <= 1'b1;  ren1 <= 1'b0;  ren2 <= 1'b1;
                end

                6: begin
                    dir_id <= 4'd4;
                    wad1 <= 5'd31; rad1 <= 5'd31; rad2 <= 5'd31;
                    wen1 <= 1'b1;  ren1 <= 1'b1;  ren2 <= 1'b1;
                end
            endcase

        end else begin
            din  <= $random;
            wad1 <= $random % 32;
            rad1 <= $random % 32;
            rad2 <= $random % 32;
            wen1 <= $random % 2;
            ren1 <= $random % 2;
            ren2 <= $random % 2;
        end
    end

endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire resetn;
    wire [15:0] din;
    wire [4:0] wad1, rad1, rad2;
    wire wen1, ren1, ren2;
    wire [15:0] dout1_opt, dout2_opt, dout1_unopt, dout2_unopt;
    wire collision_opt, collision_unopt;

    wire dir_valid;
    wire [3:0] dir_id;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, din, wad1, rad1, rad2, wen1, ren1, ren2,
                  dout1_opt, dout2_opt, collision_opt,
                  dout1_unopt, dout2_unopt, collision_unopt,
                  dir_valid, dir_id);
    end

    wire tb_match;
    assign tb_match = (dout1_opt === dout1_unopt) &&
                      (dout2_opt === dout2_unopt) &&
                      (collision_opt === collision_unopt);

    stimulus_gen stim1 (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .wad1(wad1),
        .rad1(rad1),
        .rad2(rad2),
        .wen1(wen1),
        .ren1(ren1),
        .ren2(ren2),
        .dir_valid(dir_valid),
        .dir_id(dir_id)
    );

    opt_model #(.DATA_WIDTH(16)) opt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .wad1(wad1),
        .rad1(rad1),
        .rad2(rad2),
        .wen1(wen1),
        .ren1(ren1),
        .ren2(ren2),
        .dout1(dout1_opt),
        .dout2(dout2_opt),
        .collision(collision_opt)
    );

    unopt_model #(.DATA_WIDTH(16)) unopt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .wad1(wad1),
        .rad1(rad1),
        .rad2(rad2),
        .wen1(wen1),
        .ren1(ren1),
        .ren2(ren2),
        .dout1(dout1_unopt),
        .dout2(dout2_unopt),
        .collision(collision_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;

        $display("Time=%0t | Cycle=%0d | din=%h | wad1=%d | rad1=%d | rad2=%d | wen1=%b | ren1=%b | ren2=%b | dout1_opt=%h | dout2_opt=%h | coll_opt=%b | dout1_unopt=%h | dout2_unopt=%h | coll_unopt=%b | match=%b",
                $time, clocks, din, wad1, rad1, rad2, wen1, ren1, ren2,
                dout1_opt, dout2_opt, collision_opt,
                dout1_unopt, dout2_unopt, collision_unopt,
                tb_match);


        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        if (clocks >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
