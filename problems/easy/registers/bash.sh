singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/registers/opt_delay.v core/benchmarks/easy/registers/unopt.v core/benchmarks/easy/registers/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/registers/opt_area.v core/benchmarks/easy/registers/unopt.v core/benchmarks/easy/registers/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/registers/opt_power.v core/benchmarks/easy/registers/unopt.v core/benchmarks/easy/registers/testbench.v 
singularity exec sing.sif vvp a.out