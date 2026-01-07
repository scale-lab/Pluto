# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/medium/rtllm-adder-bcd/opt_delay.v problems/medium/rtllm-adder-bcd/unopt.v problems/medium/rtllm-adder-bcd/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/rtllm-adder-bcd/opt_area.v problems/medium/rtllm-adder-bcd/unopt.v problems/medium/rtllm-adder-bcd/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/rtllm-adder-bcd/opt_power.v problems/medium/rtllm-adder-bcd/unopt.v problems/medium/rtllm-adder-bcd/testbench.v 
singularity exec sing.sif vvp a.out