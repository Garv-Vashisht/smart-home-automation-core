# Smart Home Automation Core Specification

## Finite State Machine (FSM) States
The core system is implemented as a Moore-type state machine with four operational states:
* **STATE_MANUAL (00):** System relies entirely on user overrides via physical toggle buttons.
* **STATE_SCHED (01):** System pulls predefined lighting/relay scene profiles out of Look-Up ROM blocks at scheduled intervals.
* **STATE_AUTO (02):** Environmental control loop relies actively on Sensor-Fusion logic (PIR Motion Detection + LDR Ambient Dark thresholds).
* **STATE_ALARM (03):** High-priority structural hazard exception handling. Tripped immediately by overcurrent flags, forcing all loads low and blinking the alert pin.

## Module Map
1. clk_en.v - Standard clock divider producing uniform 1kHz execution pulses.
2. debounce.v - Glitch filtering using temporal saturation checks.
3. scenes.v - Configuration profile matrix decoder acting as static ROM memory.
4. ctrl_fsm.v - Central control arbitration array evaluating priority state loops.
5. pwm8.v - Standard digital comparator generating precise analog load power steps.
