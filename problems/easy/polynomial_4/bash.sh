singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_4/opt_delay.v core/benchmarks/easy/polynomial_4/unopt.v core/benchmarks/easy/polynomial_4/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_4/opt_area.v core/benchmarks/easy/polynomial_4/unopt.v core/benchmarks/easy/polynomial_4/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/polynomial_4/opt_power.v core/benchmarks/easy/polynomial_4/unopt.v core/benchmarks/easy/polynomial_4/testbench.v 
singularity exec sing.sif vvp a.out