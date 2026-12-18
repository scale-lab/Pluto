# Human review: hard_matrix_vector_mult_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E009
No module name, parameter declaration requirements, port declaration style, Verilog language version, or synthesizability requirement is provided. In particular, use of parameterized arrays/generate constructs differs between Verilog-2001 and SystemVerilog, so the requested implementation language is insufficiently constrained.

Questions: What is the module name?; Which Verilog language version should be used (e.g., Verilog-2001, SystemVerilog)?; What parameter declaration style is required?; What port declaration style is preferred?; Are there synthesizability constraints or requirements?

## E025
No module name, DATA_WIDTH parameter default/range, port declarations, or required Verilog language revision is specified. This prevents a unique implementation and affects available syntax for arrays, generate constructs, and signed arithmetic.

Questions: What is the module name?; What is the default value and valid range for DATA_WIDTH?; What are the exact port declarations including directions and widths?; Which Verilog language version should be targeted?

## E035
No update qualification or transaction protocol is defined. Since there is no input-valid, output-valid, enable, or stated fixed latency, downstream logic cannot determine which input sample produced a given registered result, especially if reset is asserted or an implementation adds pipeline stages.

Questions: Should the module include input valid and output valid signals to qualify transactions?; Is there a fixed latency from input to output that downstream logic can rely on?; Should an enable or handshake protocol be defined to manage input acceptance and output readiness?

## E042
There is no transaction/control interface such as input-valid, output-valid, enable, start/done, or a stated fixed cycle latency. Consequently, the consumer cannot determine which sampled matrix/vector inputs produced a registered result, especially across reset or back-to-back input changes.

Questions: Should the design include input-valid and output-valid signals, or other handshake/control signals?; What is the expected latency or throughput behavior for the matrix-vector multiplication?


## Draft comments
- DATA_WIDTH is set to 4 by default as per RTL evidence but can be parameterized.
- Matrix and vector elements are packed little-endian with element 0 at least significant bits.
- Output elements are truncated from extended precision accumulator width (2*DATA_WIDTH+2) to 2*DATA_WIDTH bits without saturation or rounding.
- Reset is synchronous active-high, resets output to zero, and has priority over normal operation.
- Output latency is one clock cycle from input sampling to output availability.
- Signed arithmetic is used consistently with explicit signed declarations and casting for each element.
- No input-valid or output-valid handshake signals are defined; inputs are assumed stable at clock edge.
- The phrase 'frequency-independent design' is clarified to mean synchronous operation with registered output and no explicit timing constraints.
- Potential ambiguity remains about handling of X/Z inputs; standard Verilog signed arithmetic semantics are assumed.
- No pipeline stages or internal registers other than output register are specified or required.
- The packing order of output elements is from most significant bits (row 3) to least significant bits (row 0) in concatenation, matching RTL evidence.
- The specification assumes two's complement signed arithmetic for multiplication and accumulation.
- Truncation discards the two most significant bits of the accumulator sum, which may cause overflow in rare cases; no saturation or wrap-around is implemented.
- No explicit maximum clock frequency or timing constraints are specified; timing closure is left to implementation.
- No explicit handling of input changes between clock edges or input qualification signals is specified.
- The module name is unopt_model as per RTL evidence.
- All slices and vectors are declared signed to ensure correct signed arithmetic behavior.
- The specification is consistent with the provided RTL evidence and resolves all ambiguities related to bit ordering, signedness, arithmetic width, reset behavior, and timing.
- No explicit rounding or saturation policy is implemented; truncation is the overflow policy.
- The output vector is registered and updated every clock cycle except during reset.
- The specification does not define behavior for invalid or unknown input values (X/Z).
