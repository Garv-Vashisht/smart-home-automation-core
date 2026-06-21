@'
# Industrial Smart Home Automation Core

An advanced, high-reliability HDL automation core implemented in **Verilog (IEEE 1364-2001 / SystemVerilog 2012)**. This project demonstrates a multi-mode controller featuring asynchronous sensor fusion (PIR + LDR), look-up ROM predefined scene generation, time-based scheduler interfaces, glitch-filtering input debouncers, and high-priority hazard/overcurrent interlocks with PWM driver channels.

---

## 📂 Project Repository Structure

This repository is strictly organized according to standard silicon-industry workspace conventions:

* **`rtl/`** — Hardware Description Language (HDL) core source files (`top.v`, `ctrl_fsm.v`, etc.).
* **`tb/`** — Verification testbenches simulating real-world reactive environments (`home_tb.v`).
* **`constraints/`** — Xilinx Design Constraints (`pins.xdc`) for physical chip deployment.
* **`images/`** — High-resolution proof-of-work simulation waveform charts.
* **`docs/`** — Comprehensive project architecture and functional specifications.
* **`reports/`** — Tool-generated logic utilization summaries and timing budgets.
* **`simulation/`** & **`waveforms/`** — Local compiler outputs and raw `.vcd` tracking logs.

---

## ⚡ Key Features & Submodule Architecture

* **Central Control State Machine (`ctrl_fsm.v`)**: A Moore-type priority FSM that seamlessly handles manual overrides, automated environment responses, scheduled profiles, and immediate fault shutdowns.
* **8-Bit PWM Channel Engines (`pwm8.v`)**: Generates uniform, stable duty-cycle steps across multiple channels to provide smooth analog load power control.
* **Look-Up Table ROM Matrix (`scenes.v`)**: Stores static multidimensional configuration presets for instant scenic profile recall.
* **Glitch Isolation Debouncers (`debounce.v`)**: Employs temporal saturation up-down counters to cleanly eliminate mechanical chatter from physical input switches.

---

## 📈 Verification & Simulation Proof Gallery

The system was fully simulated using Icarus Verilog, and the behavioral traces were verified across 4 distinct edge-case operating environments.

### Scenario 1: Default Manual Control State Verification
Verifies the baseline power-on behavior where the system responds directly to manual configuration switches with standard safety constants active.
![Manual Mode](images/wave_scenario1_manual.png)

### Scenario 2: Automated Sensor-Fusion (PIR + LDR) Logic
Validates the reactive automation loop. When the ambient light sensor flags dark environments (`ldr_dark`) and motion is registered (`pir_sensor`), the FSM switches to auto mode and fires the target illumination profiles.
![Auto Mode](images/wave_scenario2_auto.png)

### Scenario 3: High-Priority Emergency Overcurrent Interlock
Tests the hardware exception handler. The instant an overcurrent spike is detected, the FSM drops out of any active operational mode, forces all load duties to zero, and latches the dedicated hardware alarm.
![Alarm Mode](images/wave_scenario3_alarm.png)

### Scenario 4: Time-Based Scheduler Event Verification
Checks the timing interface. The machine catches incoming scheduled tick flags to successfully load scene indices directly from the internal ROM blocks.
![Scheduler Mode](images/wave_scenario4_scheduler.png)

---

## 🛠️ Compilation & Local Setup Instructions

### Prerequisites
Ensure your local machine has an HDL toolchain and Python installed:
```bash
# Ubuntu / Debian
sudo apt-get install iverilog vvp python3-pip

# Windows (via Chocolatey or manual install)
choco install iverilog