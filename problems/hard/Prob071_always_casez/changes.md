# Specification Changes: Prob071_always_casez

## 1. Automated Repairs

- E001: Attempted to distinguish an all-zero input from an input with bit 0 asserted by introducing a valid output.
- The additional output port conflicts with the existing RTL interface.

## 2. Manual Repairs

- E001: Explicitly defined the shared pos=0 encoding as intentional, preserving the existing interface without a separate validity indicator.
- Limited the functional contract to binary inputs, leaving X/Z behavior unspecified.
- Preserved the original specification wording and example while incorporating the necessary functional clarifications.

## 3. Final Status and Evidence

- Original NSE findings: 1
- Findings addressed automatically: 0
- Findings addressed manually: 1
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: All four implementations return the index of the least significant asserted bit for binary inputs and return zero when no bits are asserted. No external validity indicator exists. The unoptimized implementation uses casez, the area and power implementations use hierarchical priority encoding, and the delay implementation uses Boolean encoding logic.
- Verification method: Static RTL inspection.
