# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/hard/Prob136_m2014_q6/opt_delay.v problems/hard/Prob136_m2014_q6/unopt.v problems/hard/Prob136_m2014_q6/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/hard/Prob136_m2014_q6/opt_area.v problems/hard/Prob136_m2014_q6/unopt.v problems/hard/Prob136_m2014_q6/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/hard/Prob136_m2014_q6/opt_power.v problems/hard/Prob136_m2014_q6/unopt.v problems/hard/Prob136_m2014_q6/testbench.v 
singularity exec sing.sif vvp a.out
