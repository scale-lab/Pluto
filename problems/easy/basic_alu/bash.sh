singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/basic_alu/opt_area.v core/benchmarks/easy/basic_alu/unopt.v core/benchmarks/easy/basic_alu/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/basic_alu/opt_delay.v core/benchmarks/easy/basic_alu/unopt.v core/benchmarks/easy/basic_alu/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/basic_alu/opt_power.v core/benchmarks/easy/basic_alu/unopt.v core/benchmarks/easy/basic_alu/testbench.v 
singularity exec sing.sif vvp a.out