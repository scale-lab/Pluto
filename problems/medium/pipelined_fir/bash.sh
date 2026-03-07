# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/medium/pipelined_fir/opt_delay.v problems/medium/pipelined_fir/unopt.v problems/medium/pipelined_fir/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/pipelined_fir/opt_area.v problems/medium/pipelined_fir/unopt.v problems/medium/pipelined_fir/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/pipelined_fir/opt_power.v problems/medium/pipelined_fir/unopt.v problems/medium/pipelined_fir/testbench.v 
singularity exec sing.sif vvp a.out