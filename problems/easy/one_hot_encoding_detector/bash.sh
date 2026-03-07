# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/easy/one_hot_encoding_detector/opt_area.v problems/easy/one_hot_encoding_detector/unopt.v problems/easy/one_hot_encoding_detector/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/easy/one_hot_encoding_detector/opt_delay.v problems/easy/one_hot_encoding_detector/unopt.v problems/easy/one_hot_encoding_detector/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/easy/one_hot_encoding_detector/opt_power.v problems/easy/one_hot_encoding_detector/unopt.v problems/easy/one_hot_encoding_detector/testbench.v 
singularity exec sing.sif vvp a.out