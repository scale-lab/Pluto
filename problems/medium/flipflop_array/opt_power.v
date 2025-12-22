// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic [7:0] din,
    input  logic [2:0] addr,
    input  logic       wr,
    input  logic       rd,
    input  logic       clk,
    input  logic       resetn,
    output logic [7:0] dout,
    output logic       error
);
    logic [7:0] mem [7:0];

    logic [7:0] dout_int;
    logic       error_int;


    wire wr_only  =  wr & ~rd;   
    wire rd_only  = ~wr &  rd;   
    wire nop_op   = ~wr & ~rd;   
    wire ill_op   =  wr &  rd;  


    logic [7:0] addr_dec;
    always_comb begin
        case (addr)
            3'd0: addr_dec = 8'b0000_0001;
            3'd1: addr_dec = 8'b0000_0010;
            3'd2: addr_dec = 8'b0000_0100;
            3'd3: addr_dec = 8'b0000_1000;
            3'd4: addr_dec = 8'b0001_0000;
            3'd5: addr_dec = 8'b0010_0000;
            3'd6: addr_dec = 8'b0100_0000;
            3'd7: addr_dec = 8'b1000_0000;
            default: addr_dec = 8'b0000_0000;
        endcase
    end

    wire [7:0] we = {8{wr_only}} & addr_dec;


    genvar gi;
    generate
        for (gi = 0; gi < 8; gi++) begin : G_MEM
            always_ff @(posedge clk) begin
                if (!resetn) begin
                    mem[gi] <= 8'h00;
                end else if (we[gi]) begin
                    if (mem[gi] != din) mem[gi] <= din;  
                end
            end
        end
    endgenerate


    always_ff @(posedge clk) begin
        if (!resetn) begin
            dout_int  <= 8'h00;
            error_int <= 1'b0;
        end else begin
            case (1'b1)
                nop_op: begin
                    if (dout_int  != 8'h00) dout_int  <= 8'h00;
                    if (error_int != 1'b0 ) error_int <= 1'b0;
                end
                wr_only: begin
                    if (dout_int  != 8'h00) dout_int  <= 8'h00;
                    if (error_int != 1'b0 ) error_int <= 1'b0;
                end
                rd_only: begin
                    if (dout_int  != mem[addr]) dout_int  <= mem[addr];
                    if (error_int != 1'b0)      error_int <= 1'b0;
                end
                default: begin 
                    if (dout_int  != 8'h00) dout_int  <= 8'h00;
                    if (error_int != 1'b1 ) error_int <= 1'b1;
                end
            endcase
        end
    end

    assign dout  = dout_int;
    assign error = error_int;
endmodule
