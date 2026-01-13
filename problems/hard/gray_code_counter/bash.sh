# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/hard/gray_code_counter/opt_delay.v problems/hard/gray_code_counter/unopt.v problems/hard/gray_code_counter/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/hard/gray_code_counter/opt_area.v problems/hard/gray_code_counter/unopt.v problems/hard/gray_code_counter/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/hard/gray_code_counter/opt_power.v problems/hard/gray_code_counter/unopt.v problems/hard/gray_code_counter/testbench.v 
singularity exec sing.sif vvp a.out