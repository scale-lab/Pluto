singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/fizzbuzz/opt_area.v core/benchmarks/easy/fizzbuzz/unopt.v core/benchmarks/easy/fizzbuzz/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/fizzbuzz/opt_delay.v core/benchmarks/easy/fizzbuzz/unopt.v core/benchmarks/easy/fizzbuzz/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/fizzbuzz/opt_power.v core/benchmarks/easy/fizzbuzz/unopt.v core/benchmarks/easy/fizzbuzz/testbench.v 
singularity exec sing.sif vvp a.out