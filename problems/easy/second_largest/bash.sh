singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/second_largest/opt_delay.v core/benchmarks/easy/second_largest/unopt.v core/benchmarks/easy/second_largest/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/second_largest/opt_area.v core/benchmarks/easy/second_largest/unopt.v core/benchmarks/easy/second_largest/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/second_largest/opt_power.v core/benchmarks/easy/second_largest/unopt.v core/benchmarks/easy/second_largest/testbench.v 
singularity exec sing.sif vvp a.out