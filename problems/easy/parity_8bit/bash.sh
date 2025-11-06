singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/parity_8bit/opt_area.v core/benchmarks/easy/parity_8bit/unopt.v core/benchmarks/easy/parity_8bit/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/parity_8bit/opt_delay.v core/benchmarks/easy/parity_8bit/unopt.v core/benchmarks/easy/parity_8bit/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/parity_8bit/opt_power.v core/benchmarks/easy/parity_8bit/unopt.v core/benchmarks/easy/parity_8bit/testbench.v 
singularity exec sing.sif vvp a.out