# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/Prob139_2013_q2bfsm/opt_delay.v core/benchmarks/hard/Prob139_2013_q2bfsm/unopt.v core/benchmarks/hard/Prob139_2013_q2bfsm/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/Prob139_2013_q2bfsm/opt_area.v core/benchmarks/hard/Prob139_2013_q2bfsm/unopt.v core/benchmarks/hard/Prob139_2013_q2bfsm/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/hard/Prob139_2013_q2bfsm/opt_power.v core/benchmarks/hard/Prob139_2013_q2bfsm/unopt.v core/benchmarks/hard/Prob139_2013_q2bfsm/testbench.v 
singularity exec sing.sif vvp a.out
