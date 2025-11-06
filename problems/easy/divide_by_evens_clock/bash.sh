singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/divide_by_evens_clock/opt_area.v core/benchmarks/easy/divide_by_evens_clock/unopt.v core/benchmarks/easy/divide_by_evens_clock/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/divide_by_evens_clock/opt_delay.v core/benchmarks/easy/divide_by_evens_clock/unopt.v core/benchmarks/easy/divide_by_evens_clock/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/divide_by_evens_clock/opt_power.v core/benchmarks/easy/divide_by_evens_clock/unopt.v core/benchmarks/easy/divide_by_evens_clock/testbench.v 
singularity exec sing.sif vvp a.out