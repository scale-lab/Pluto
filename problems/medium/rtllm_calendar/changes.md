# Specification Changes: rtllm_calendar

## 1. Automated Repairs

- E001: Preserved the six-bit Hours output and explicitly defined valid hour encodings as 0 through 23 during normal operation after reset.
- E002: Left invalid or corrupted hour-state behavior unspecified outside reset conditions.

## 2. Manual Repairs

- Preserved the original specification structure and incorporated the hour encoding clarifications.
- Removed the requirement for three separate always blocks, allowing equivalent implementations.
- Corrected inconsistent references to Min to match the Mins port name.

## 3. Final Status and Evidence

- Original NSE findings: 2
- Findings addressed automatically: 2
- Findings addressed manually: 0
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: All four implementations provide six-bit outputs, active-high asynchronous reset, and hour counting from 0 through 23. The unoptimized implementation uses three always blocks and a six-bit hour register. All three optimized implementations use one always block and a five-bit internal hour register zero-extended to the six-bit output.
- Verification method: Static RTL inspection.
