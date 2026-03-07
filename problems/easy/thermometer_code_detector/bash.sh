# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
singularity exec sing.sif iverilog -g2012 problems/thermometer_code_detector/opt_delay.v problems/thermometer_code_detector/unopt.v problems/thermometer_code_detector/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/thermometer_code_detector/opt_area.v problems/thermometer_code_detector/unopt.v problems/thermometer_code_detector/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 problems/thermometer_code_detector/opt_power.v problems/thermometer_code_detector/unopt.v problems/thermometer_code_detector/testbench.v 
singularity exec sing.sif vvp a.out