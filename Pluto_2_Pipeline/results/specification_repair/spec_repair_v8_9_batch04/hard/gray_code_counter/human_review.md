# Human review: hard_gray_code_counter_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

No human review flags recorded.

## Draft comments
- The original wording 'goes to 0' for resetn was ambiguous and implied asynchronous reset; it has been clarified to synchronous reset sampled on posedge clk.
- The LSB pattern description was corrected to match the standard reflected binary Gray code sequence starting at zero.
- The active clock edge for state updates and synchronous reset is explicitly specified as the rising edge (posedge) of clk, consistent with RTL evidence.
- No timing assumptions for resetn setup/hold are specified; it is assumed that resetn meets these requirements for synchronous operation.
- The specification now clearly states the synchronous reset and counting behavior on the rising edge of clk, removing ambiguity.
