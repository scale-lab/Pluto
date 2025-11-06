singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/stopwatch_timer/opt_delay.v core/benchmarks/easy/stopwatch_timer/unopt.v core/benchmarks/easy/stopwatch_timer/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/stopwatch_timer/opt_area.v core/benchmarks/easy/stopwatch_timer/unopt.v core/benchmarks/easy/stopwatch_timer/testbench.v 
singularity exec sing.sif vvp a.out

singularity exec sing.sif iverilog -g2012 core/benchmarks/easy/stopwatch_timer/opt_power.v core/benchmarks/easy/stopwatch_timer/unopt.v core/benchmarks/easy/stopwatch_timer/testbench.v 
singularity exec sing.sif vvp a.out