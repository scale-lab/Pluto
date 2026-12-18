# medium_rtllm_calendar_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,19 +1,32 @@
-Please act as a professional verilog designer.
+Module: Perpetual Calendar
 
-Implement a module of perpetual calendar. The starting value of Secs, Mins, and Hours are all 0. Both Secs and Mins loop continuously from 0 to 59. When Secs=59, Min increases by 1 at the next cycle, and when Min=59 && Secs=59, Hours increases by 1 at the next cycle. Hours is counted from the 0-23 cycle.
+Description:
+This module implements a perpetual calendar counter that tracks hours, minutes, and seconds. The counters start at zero and increment with each clock cycle. Seconds and minutes count from 0 to 59, wrapping back to 0 after reaching 59. Hours count from 0 to 23, wrapping back to 0 after reaching 23.
 
+Inputs:
+- CLK: Clock input signal.
+- RST: Active high asynchronous reset signal.
 
-Input ports:
-    CLK: Clock input
-    RST: Active high reset signal
+Outputs:
+- Hours: 6-bit output register representing the current hour value, valid range 0 to 23 inclusive.
+- Mins: 6-bit output register representing the current minute value, valid range 0 to 59 inclusive.
+- Secs: 6-bit output register representing the current second value, valid range 0 to 59 inclusive.
 
-Output ports:
-    Hours: 6-bit output representing the current hours
-    Mins: 6-bit output representing the current minutes
-    Secs: 6-bit output representing the current seconds
+Behavior:
+- On the rising edge of CLK or RST:
+  - If RST is high, Hours, Mins, and Secs are asynchronously reset to 0.
+  - Otherwise, Secs increments by 1 each clock cycle. When Secs reaches 59, it wraps to 0 on the next cycle.
+  - When Secs wraps from 59 to 0, Mins increments by 1. Mins counts from 0 to 59 and wraps to 0 after 59.
+  - When both Mins and Secs wrap from 59 to 0, Hours increments by 1. Hours counts from 0 to 23 and wraps to 0 after 23.
 
-Implementation:
-The calendar module uses three always blocks to update the values of seconds, minutes, and hours based on the clock signal and reset signal.
-The first always block triggers on the positive edge of the clock signal (posedge CLK) or the positive edge of the reset signal (posedge RST). It checks if the reset signal is active (RST) and sets the seconds value (Secs) to 0. If the seconds value is 59, it wraps around and sets the seconds value to 0. Otherwise, it increments the seconds value by 1.
-The second always block also triggers on the positive edge of the clock signal or the positive edge of the reset signal. It handles the minutes value (Mins). If the reset signal is active, it sets the minutes value to 0. If both the minutes and seconds values are 59, it wraps around and sets the minutes value to 0. If the seconds value is 59, it increments the minutes value by 1. Otherwise, it keeps the minutes value unchanged.
-The third always block triggers on the positive edge of the clock signal or the positive edge of the reset signal. It handles the hours value (Hours). If the reset signal is active, it sets the hours value to 0. If the hours, minutes, and seconds values are all at their maximum (23, 59, and 59 respectively), it wraps around and sets the hours value to 0. If the minutes and seconds values are both 59, it increments the hours value by 1. Otherwise, it keeps the hours value unchanged.
+Notes on Hours Output Width and Validity:
+- Although Hours is a 6-bit output (capable of encoding 0 to 63), only values 0 through 23 are valid during normal operation after reset.
+- The internal logic ensures Hours cycles correctly within 0 to 23.
+- The specification does not define behavior for invalid or corrupted Hours states outside this range.
+- The asynchronous reset (RST) ensures recovery to a valid Hours state (0) if corrupted or unknown states occur.
+
+Implementation Details:
+- Three separate always blocks triggered on posedge CLK or posedge RST update Secs, Mins, and Hours respectively.
+- Each always block handles reset and counting logic as described above.
+
+This specification assumes that the 6-bit width for Hours is acceptable and relies on internal logic and reset to maintain valid values. No additional validity or error signaling is provided for invalid Hours encodings.
```
