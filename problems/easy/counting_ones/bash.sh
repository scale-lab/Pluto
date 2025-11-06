singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/counting_ones/opt_area.v core/benchmarks/easy/counting_ones/unopt.v core/benchmarks/easy/counting_ones/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/counting_ones/opt_delay.v core/benchmarks/easy/counting_ones/unopt.v core/benchmarks/easy/counting_ones/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/counting_ones/opt_power.v core/benchmarks/easy/counting_ones/unopt.v core/benchmarks/easy/counting_ones/testbench.v 
singularity exec sing.sif vvp a.out