singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/trailing_zeroes/opt_delay.v core/benchmarks/easy/trailing_zeroes/unopt.v core/benchmarks/easy/trailing_zeroes/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/trailing_zeroes/opt_area.v core/benchmarks/easy/trailing_zeroes/unopt.v core/benchmarks/easy/trailing_zeroes/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/trailing_zeroes/opt_power.v core/benchmarks/easy/trailing_zeroes/unopt.v core/benchmarks/easy/trailing_zeroes/testbench.v 
singularity exec sing.sif vvp a.out