# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/binary_to_thermometer_decoder/opt_area.v core/benchmarks/easy/binary_to_thermometer_decoder/unopt.v core/benchmarks/easy/binary_to_thermometer_decoder/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/binary_to_thermometer_decoder/opt_delay.v core/benchmarks/easy/binary_to_thermometer_decoder/unopt.v core/benchmarks/easy/binary_to_thermometer_decoder/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/binary_to_thermometer_decoder/opt_power.v core/benchmarks/easy/binary_to_thermometer_decoder/unopt.v core/benchmarks/easy/binary_to_thermometer_decoder/testbench.v 
singularity exec sing.sif vvp a.out