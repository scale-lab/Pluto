# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/easy/divide_by_evens_clock/opt_area.v problems/easy/divide_by_evens_clock/unopt.v problems/easy/divide_by_evens_clock/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/easy/divide_by_evens_clock/opt_delay.v problems/easy/divide_by_evens_clock/unopt.v problems/easy/divide_by_evens_clock/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/easy/divide_by_evens_clock/opt_power.v problems/easy/divide_by_evens_clock/unopt.v problems/easy/divide_by_evens_clock/testbench.v 
singularity exec sing.sif vvp a.out