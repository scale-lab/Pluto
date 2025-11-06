singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/fibonacci_generator/opt_area.v core/benchmarks/easy/fibonacci_generator/unopt.v core/benchmarks/easy/fibonacci_generator/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/fibonacci_generator/opt_delay.v core/benchmarks/easy/fibonacci_generator/unopt.v core/benchmarks/easy/fibonacci_generator/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/fibonacci_generator/opt_power.v core/benchmarks/easy/fibonacci_generator/unopt.v core/benchmarks/easy/fibonacci_generator/testbench.v 
singularity exec sing.sif vvp a.out