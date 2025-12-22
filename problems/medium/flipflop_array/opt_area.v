// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic        clk,
    input  logic        resetn,   
    input  logic [7:0]  din,
    input  logic [2:0]  addr,
    input  logic        wr,
    input  logic        rd,
    output logic [7:0]  dout,
    output logic        error
);
    logic [7:0] mem [0:7];

    logic [7:0] valid;

    logic [7:0] read_word;
    always_comb begin
        case (addr)
            3'd0: read_word = mem[0];
            3'd1: read_word = mem[1];
            3'd2: read_word = mem[2];
            3'd3: read_word = mem[3];
            3'd4: read_word = mem[4];
            3'd5: read_word = mem[5];
            3'd6: read_word = mem[6];
            3'd7: read_word = mem[7];
            default: read_word = 8'h00;
        endcase
    end

    wire addr_valid = valid[addr];

    always_ff @(posedge clk) begin
        if (!resetn) begin
            dout  <= 8'h00;     
            error <= 1'b0;
            valid <= 8'h00;     
        end else begin
            error <= rd & wr;

            if (wr & ~rd) begin
                mem[addr]   <= din;
                valid[addr] <= 1'b1;
                dout        <= 8'h00;  
            end
            else if (rd & ~wr) begin
                dout <= addr_valid ? read_word : 8'h00;
            end
            else begin
                dout  <= 8'h00;
            end
        end
    end
endmodule
