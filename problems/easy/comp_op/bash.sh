singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/comp_op/opt_delay.v core/benchmarks/easy/comp_op/unopt.v core/benchmarks/easy/comp_op/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/comp_op/opt_area.v core/benchmarks/easy/comp_op/unopt.v core/benchmarks/easy/comp_op/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/comp_op/opt_power.v core/benchmarks/easy/comp_op/unopt.v core/benchmarks/easy/comp_op/testbench.v 
singularity exec sing.sif vvp a.out