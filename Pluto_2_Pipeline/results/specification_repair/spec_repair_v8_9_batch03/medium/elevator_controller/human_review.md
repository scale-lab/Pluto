# Human review: medium_elevator_controller_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E001
No movement-completion, destination-reached, floor-position, limit-switch, or stop input is specified. With only these inputs, a moving state has no defined condition under which it can safely terminate.

Questions: What input signals or conditions indicate that the elevator has reached its destination or should stop moving?; How should the FSM transition from MOVING_UP or MOVING_DOWN back to IDLE or other states?

## E002
The FSM behavior is incomplete because no completion, floor-arrival, stop, direction-change, or emergency input is defined. Once MOVING_UP or MOVING_DOWN is entered, the specified inputs do not define when or how the controller returns to IDLE.

Questions: What inputs or events signal arrival at a floor or completion of movement to allow transition back to IDLE?

## E003
The state model lacks physical safety and operational interlocks expected for an elevator, such as floor position/limits, door status, obstruction handling, motor enable sequencing, and motion completion. Without at least arrival/limit inputs, MOVING_UP and MOVING_DOWN can persist indefinitely and potentially command motion beyond valid travel limits.

Questions: What physical inputs and safety interlocks must be included to ensure safe elevator operation and proper state transitions?; How should the FSM handle arrival at floors and motion completion to exit MOVING_UP and MOVING_DOWN states?; Are door status and obstruction signals required to prevent unsafe state transitions or motion commands?

## E004
A three-state elevator motion model lacks an arrival/floor-completion input or state. Requests alone cannot determine when the elevator has reached its destination, so they are insufficient to safely control movement termination.

Questions: Should the design include an arrival or floor-completion input signal to indicate when the elevator reaches a floor?; If so, what is the name and behavior of this signal?; Alternatively, should additional states be added to model arrival and stopping behavior?

## E005
No completion/arrival/stop input exists to terminate MOVING_UP. Once MOVING_UP is entered, the specified interface provides no unambiguous condition under which the state should leave MOVING_UP.

Questions: What input or event signals the elevator has arrived or should stop moving up, allowing transition from MOVING_UP to another state?

## E007
There is no completion, arrival, stop, floor-sensor, door, or motion-done input. Therefore, no specified condition exists for leaving MOVING_UP or MOVING_DOWN and returning to IDLE. The FSM can remain in a moving state indefinitely.

Questions: What input signals or conditions indicate arrival or completion of movement to allow transitioning from MOVING_UP or MOVING_DOWN back to IDLE?


## Draft comments
- The specification now explicitly defines that MOVING_DOWN state terminates and transitions back to IDLE when down_request is deasserted, consistent with RTL evidence.
- The MOVING_UP state termination condition remains unspecified in the original findings and is not addressed here; it may require further clarification.
- No inputs for arrival, floor position, door status, or safety interlocks are included, which may limit safe operation in a real elevator system.
- The assumption that deassertion of request signals indicates movement completion may not be sufficient for all elevator control scenarios.
- Human review is still recommended for other findings (E001-E005, E007) related to movement completion and safety inputs.
