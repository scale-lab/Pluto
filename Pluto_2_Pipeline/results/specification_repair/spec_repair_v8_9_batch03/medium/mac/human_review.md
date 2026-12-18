# Human review: medium_mac_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E043
No microarchitecture or latency is specified. The module may use four parallel multipliers and finish after one registered cycle, one reused multiplier over four or more cycles, or a pipelined implementation. These alternatives have different start-to-done timing, throughput, and input-stability requirements.

Questions: What is the intended latency from start assertion to done assertion?; Should the design use parallel multipliers or a time-multiplexed multiplier?; What are the input stability and throughput requirements during computation?


## Draft comments
- The specification now explicitly defines the start signal as level-sensitive and accepted only in IDLE state, preventing multiple concurrent computations.
- The handshake protocol is clarified: start is accepted only when idle, done pulses for one cycle after computation, and no ready/busy signal is provided but implicit backpressure exists.
- The module uses a sequential multiply-accumulate approach over five clock cycles total (start acceptance plus four accumulation cycles plus output cycle).
- Input vectors are sampled combinationally each cycle during RUN state; inputs must be stable only during their respective sampling cycles, not throughout the entire computation.
- Intermediate arithmetic widths are explicitly specified to prevent truncation and overflow: products are 2W bits zero-extended to 2W+2 bits before accumulation in a 2W+2-bit accumulator.
- Reset is asynchronous active-high with immediate effect and priority over other inputs; done is cleared during reset.
- Output Z retains the last valid result stable after done deasserts until the next computation or reset.
- Done and Z are registered and updated simultaneously on the rising clock edge; done is asserted for exactly one clock cycle.
- The width expression for Z is clarified as 2*W + 2 bits, declared as [2*W+1:0], unsigned.
- The specification assumes a single multiplier and accumulator reused sequentially, consistent with the RTL evidence.
- Potential ambiguity remains regarding default or allowed range for W beyond W >= 1; no default value is specified.
- No ready or busy output signal is provided; the handshake relies on start acceptance only in IDLE and done signaling completion.
- The specification does not address pipelining or throughput beyond single-operation serialization.
- No explicit mention of metastability or synchronization of asynchronous inputs beyond reset is included.
- The specification assumes inputs are stable during their sampling cycles but does not require latching all inputs at start, which may affect external timing constraints.
- No explicit error or invalid input handling is specified.
- No mention of power or area optimization constraints.
- No mention of timing constraints or maximum clock frequency.
- No mention of testability or debug features.
- No mention of support for signed inputs or outputs; all arithmetic is unsigned.
