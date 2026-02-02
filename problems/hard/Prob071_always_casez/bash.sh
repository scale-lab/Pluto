# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/hard/Prob071_always_casez/opt_delay.v problems/hard/Prob071_always_casez/unopt.v problems/hard/Prob071_always_casez/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/hard/Prob071_always_casez/opt_area.v problems/hard/Prob071_always_casez/unopt.v problems/hard/Prob071_always_casez/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/hard/Prob071_always_casez/opt_power.v problems/hard/Prob071_always_casez/unopt.v problems/hard/Prob071_always_casez/testbench.v 
singularity exec sing.sif vvp a.out
