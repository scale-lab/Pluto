singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_3/opt_delay.v core/benchmarks/easy/polynomial_3/unopt.v core/benchmarks/easy/polynomial_3/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_3/opt_area.v core/benchmarks/easy/polynomial_3/unopt.v core/benchmarks/easy/polynomial_3/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_3/opt_power.v core/benchmarks/easy/polynomial_3/unopt.v core/benchmarks/easy/polynomial_3/testbench.v 
singularity exec sing.sif vvp a.out