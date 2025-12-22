// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module stimulus_gen (
    input clk,
    output reg resetn
);
    initial begin
        resetn = 0;
        #25 resetn = 1;  
    end
endmodule

module tb();
    reg clk = 0;
    always #5 clk = ~clk;

    wire resetn;
    reg signed [63:0] matrix_flat;   
    reg signed [15:0] vector_flat;  
    wire signed [31:0] result_flat; 

    reg signed [3:0] matrix [0:15];
    reg signed [3:0] vector [0:3]; 
    reg signed [7:0] ref_result [0:3]; 
    reg signed [31:0] ref_flat;
    
    reg signed [31:0] ref_pipeline [0:3];
    reg valid_pipeline [0:3];

    integer i, j;
    integer clocks = 0;
    integer errors = 0;
    integer matches = 0;

    stimulus_gen stim(.clk(clk), .resetn(resetn));

    opt_model dut(
        .clk(clk),
        .rst(~resetn),
        .matrix_flat(matrix_flat),
        .vector_flat(vector_flat),
        .result_flat(result_flat)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
        
        ref_pipeline[0] = 0;
        ref_pipeline[1] = 0;
        ref_pipeline[2] = 0;
        ref_pipeline[3] = 0;
        valid_pipeline[0] = 0;
        valid_pipeline[1] = 0;
        valid_pipeline[2] = 0;
        valid_pipeline[3] = 0;
    end

    task generate_inputs_and_ref;
        begin

            for (i = 0; i < 16; i = i + 1)
                matrix[i] = $random;
            for (i = 0; i < 4; i = i + 1)
                vector[i] = $random;


            matrix_flat = 0;
            vector_flat = 0;
            for (i = 0; i < 16; i = i + 1)
                matrix_flat[i*4 +: 4] = matrix[i];
            for (i = 0; i < 4; i = i + 1)
                vector_flat[i*4 +: 4] = vector[i];


            for (i = 0; i < 4; i = i + 1) begin
                ref_result[i] = 0;
                for (j = 0; j < 4; j = j + 1)
                    ref_result[i] = ref_result[i] + (matrix[i*4 + j] * vector[j]);
            end
            ref_flat = {ref_result[3], ref_result[2], ref_result[1], ref_result[0]};
        end
    endtask

    always @(posedge clk) begin
        if (resetn) begin
            clocks = clocks + 1;

            ref_pipeline[3] <= ref_pipeline[2];
            ref_pipeline[2] <= ref_pipeline[1];
            ref_pipeline[1] <= ref_pipeline[0];
            valid_pipeline[3] <= valid_pipeline[2];
            valid_pipeline[2] <= valid_pipeline[1];
            valid_pipeline[1] <= valid_pipeline[0];

            generate_inputs_and_ref();
            ref_pipeline[0] <= ref_flat;
            valid_pipeline[0] <= 1;

            if (valid_pipeline[3]) begin
                if (result_flat !== ref_pipeline[3]) begin
                    $display("MISMATCH @ cycle %0d | Expected: %h | Got: %h", clocks, ref_pipeline[3], result_flat);
                    errors = errors + 1;
                end else begin
                    $display("MATCH @ cycle %0d | Output: %h", clocks, result_flat);
                    matches = matches + 1;
                end
            end

            if (clocks >= 50) begin  
                $display("===============================================");
                $display("Simulation completed.");
                $display("Total matches: %0d", matches);
                $display("Total mismatches: %0d", errors);
                $display("Simulation finished at %0d ps", $time);
                $display("===============================================");
                $finish;
            end
        end
    end

endmodule