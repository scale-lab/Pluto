# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/Prob037_review2015_count1k/opt_delay.v core/benchmarks/hard/Prob037_review2015_count1k/unopt.v core/benchmarks/hard/Prob037_review2015_count1k/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/Prob037_review2015_count1k/opt_area.v core/benchmarks/hard/Prob037_review2015_count1k/unopt.v core/benchmarks/hard/Prob037_review2015_count1k/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/Prob037_review2015_count1k/opt_power.v core/benchmarks/hard/Prob037_review2015_count1k/unopt.v core/benchmarks/hard/Prob037_review2015_count1k/testbench.v 
singularity exec sing.sif vvp a.out
