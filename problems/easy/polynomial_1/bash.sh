singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_1/opt_delay.v core/benchmarks/easy/polynomial_1/unopt.v core/benchmarks/easy/polynomial_1/testbench_pipe.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_1/opt_area.v core/benchmarks/easy/polynomial_1/unopt.v core/benchmarks/easy/polynomial_1/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_1/opt_power.v core/benchmarks/easy/polynomial_1/unopt.v core/benchmarks/easy/polynomial_1/testbench.v 
singularity exec sing.sif vvp a.out