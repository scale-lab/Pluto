# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/medium/divisible_by_three/opt_delay.v problems/medium/divisible_by_three/unopt.v problems/medium/divisible_by_three/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/divisible_by_three/opt_area.v problems/medium/divisible_by_three/unopt.v problems/medium/divisible_by_three/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/divisible_by_three/opt_power.v problems/medium/divisible_by_three/unopt.v problems/medium/divisible_by_three/testbench.v 
singularity exec sing.sif vvp a.out