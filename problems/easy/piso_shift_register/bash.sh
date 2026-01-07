# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
singularity exec sing.sif iverilog -g2012 problems/easy/piso_shift_register/opt_area.v problems/easy/piso_shift_register/unopt.v problems/easy/piso_shift_register/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/easy/piso_shift_register/opt_delay.v problems/easy/piso_shift_register/unopt.v problems/easy/piso_shift_register/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/easy/piso_shift_register/opt_power.v problems/easy/piso_shift_register/unopt.v problems/easy/piso_shift_register/testbench.v 
singularity exec sing.sif vvp a.out