singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/majority/opt_delay.v core/benchmarks/easy/majority/unopt.v core/benchmarks/easy/majority/testbench.v 
singularity exec sing.sif vvp a.out