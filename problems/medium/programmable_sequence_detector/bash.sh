# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/medium/programmable_sequence_detector/opt_delay.v problems/medium/programmable_sequence_detector/unopt.v problems/medium/programmable_sequence_detector/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/programmable_sequence_detector/opt_area.v problems/medium/programmable_sequence_detector/unopt.v problems/medium/programmable_sequence_detector/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/medium/programmable_sequence_detector/opt_power.v problems/medium/programmable_sequence_detector/unopt.v problems/medium/programmable_sequence_detector/testbench.v 
singularity exec sing.sif vvp a.out