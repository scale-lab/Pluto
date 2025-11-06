singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/multiplier_sel/opt_delay.v core/benchmarks/easy/multiplier_sel/unopt.v core/benchmarks/easy/multiplier_sel/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/multiplier_sel/opt_area.v core/benchmarks/easy/multiplier_sel/unopt.v core/benchmarks/easy/multiplier_sel/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/multiplier_sel/opt_power.v core/benchmarks/easy/multiplier_sel/unopt.v core/benchmarks/easy/multiplier_sel/testbench.v 
singularity exec sing.sif vvp a.out