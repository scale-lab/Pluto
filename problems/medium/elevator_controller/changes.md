# Specification Changes: elevator_controller

## 1. Automated Repairs

- E001, E002: Defined movement termination through deassertion of the corresponding directional request.
- E005: Defined the transition from MOVING_UP to IDLE when up_request is deasserted.
- E006: Defined the transition from MOVING_DOWN to IDLE when down_request is deasserted.
- E007: Clarified that movement states persist while their corresponding requests remain asserted.
- Introduced an unsupported assumption linking request deassertion to physical movement completion.

## 2. Manual Repairs

- E003: Clarified that physical safety interlocks are outside the scope of the request-driven FSM.
- E004: Clarified that physical floor and destination detection are outside the scope of the controller.
- Removed the unsupported assumption that request deassertion indicates physical movement completion.
- Preserved the three-bit state parameters and two-bit state output encoding.
- Explicitly defined upward request priority in IDLE.
- Clarified that direct transitions between movement states are not permitted.
- Reorganized the state transition descriptions for readability.

## 3. Final Status and Evidence

- Original NSE findings: 7
- Findings addressed automatically: 5
- Findings addressed manually: 2
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: Asynchronous active-high reset; three-bit state parameters; two-bit state output; upward request priority in IDLE; return to IDLE upon deassertion of the corresponding directional request.
- Verification method: Static RTL inspection.
