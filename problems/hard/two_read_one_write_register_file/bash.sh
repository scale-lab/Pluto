# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/two_read_one_write_register_file/opt_delay.v core/benchmarks/hard/two_read_one_write_register_file/unopt.v core/benchmarks/hard/two_read_one_write_register_file/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/two_read_one_write_register_file/opt_area.v core/benchmarks/hard/two_read_one_write_register_file/unopt.v core/benchmarks/hard/two_read_one_write_register_file/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/two_read_one_write_register_file/opt_power.v core/benchmarks/hard/two_read_one_write_register_file/unopt.v core/benchmarks/hard/two_read_one_write_register_file/testbench.v 
singularity exec sing.sif vvp a.out