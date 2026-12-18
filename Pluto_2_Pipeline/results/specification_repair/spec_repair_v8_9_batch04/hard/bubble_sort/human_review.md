# Human review: hard_bubble_sort_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E017
No memory organization is specified: depth, write address, read address, fill count, overwrite/wrap behavior, initialization, and the condition under which memory contains a complete vector are all missing. A single BITWIDTH-bit din input cannot define loading of the claimed multiword vector without this protocol.

Questions: What is the memory depth and organization for storing the input words?; How are write and read addresses managed during input loading and output sorting?; What is the fill count or condition indicating the memory contains a complete vector?; Is there wrap-around or overwrite behavior when loading inputs?; How is the memory initialized or reset?; What is the exact protocol for loading the multiword vector from the single BITWIDTH-bit din input given only one input word at a time?

## E020
Bubble sort is an iterative algorithm requiring repeated compare/swap passes. A one-cycle implementation would need a fully unrolled combinational sorting network for a fixed, explicitly defined number of elements, not an ordinary sequential bubble-sort implementation. The number of elements is itself ambiguous, and no clock-period/combinational-delay requirement is supplied; therefore the one-cycle claim is not implementable as a complete timing specification.

Questions: What is the exact number of elements to be sorted?; Is the one-cycle timing requirement mandatory, or can a multi-cycle implementation be accepted?; If one-cycle is mandatory, should the design use a fully unrolled combinational sorting network instead of iterative bubble sort?

## E049
The output description contains a spelling error and, more importantly, does not define memory organization, word indices, packing direction, or whether the extra output bit belongs to the concatenation. These omissions prevent an unambiguous RTL interface.

Questions: How is the memory organized and indexed for the stored words?; What is the exact packing order of the words in the output bitstream?; Does the extra output bit belong to the concatenation or serve a different purpose?; Should 'concantenated' be corrected to 'concatenated'?

## E050
The output width is inconsistent with a concatenation of eight BITWIDTH-bit stored words, which requires exactly 8*BITWIDTH bits. The extra +1 bit has no defined purpose, position, reset value relative to the packed data, or sorting interpretation.

Questions: Should the output width be exactly 8*BITWIDTH bits to match the concatenation of eight BITWIDTH-bit words, or what is the intended purpose and position of the extra +1 bit?


## Draft comments
- The extra leading bit in the output 'dout' is unused padding and always zero, explicitly added in the RTL to match interface width.
- The output vector concatenation order places the smallest sorted value in the most significant bits and the largest in the least significant bits, which is a nonstandard ordering for descending sort but matches the RTL implementation.
- The asynchronous 'sortit' input is used synchronously within the module by gating memory writes and output updates inside clocked always_ff blocks, avoiding metastability issues despite the asynchronous origin.
- The bubble sort is implemented combinationally within one clock cycle when sortit=1, producing the sorted vector combinationally before registering it on the rising clock edge.
- Input capture is strictly gated by sortit=0, with a 3-bit address counter ensuring exactly eight words are captured sequentially before sorting.
- Reset is synchronous active low, with priority over sortit, clearing internal memory, address counter, and output synchronously on the clock edge.
- The specification clarifies timing relationships between sortit assertion, input capture, sorting, and output validity, ensuring stable and glitch-free operation.
- No explicit handshake or synchronization circuit for the asynchronous sortit input is specified, but the RTL uses it synchronously in clocked logic, effectively synchronizing it implicitly.
- The specification assumes BITWIDTH >= 1 to avoid zero-width ports and invalid operations.
- The specification resolves contradictory or ambiguous wording about sorting order and output vector indexing to align with RTL evidence.
