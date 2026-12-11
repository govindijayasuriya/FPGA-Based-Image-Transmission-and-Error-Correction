# FPGA Hardware Interface Design and Verification

## 1. Objective

The objective of this phase is to prepare the Hamming(12,8) error correction and BPSK-based image transmission system for implementation on the Nexys A7-100T FPGA development board.

The hardware interface allows users to control image transmission, configure error injection, enable or disable error correction, and inspect reconstructed pixel values using physical switches, push buttons and LEDs.

## 2. Development Environment

| Parameter | Description |
|---|---|
| FPGA board | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Development tool | Vivado 2026.2 |
| Hardware description language | Verilog |
| System clock | 100 MHz |
| Clock period | 10 ns |
| Image dimensions | 8 × 8 pixels |
| Pixel width | 8 bits |
| Error correction | Hamming(12,8) |
| Modulation | BPSK |

## 3. Hardware Interface Architecture

The board-level FPGA interface integrates the existing image transmission system with physical input and output devices.

The main components are:

- Reset synchronization and release conditioning.
- Start button synchronization and debouncing.
- Switch input synchronization.
- Transmission configuration registers.
- Hamming encoder and decoder.
- BPSK transceiver.
- Error injection module.
- FSM controller.
- Original image ROM.
- Reconstructed image RAM.
- LED output interface.

## 4. Hardware Input Assignments

| Input | Function |
|---|---|
| CLK100MHZ | 100 MHz system clock |
| BTNC | Start image transmission |
| BTNU | Reset system |
| SW[5:0] | Reconstructed pixel address |
| SW[9:6] | Error injection position |
| SW[10] | Error injection enable |
| SW[11] | Error correction enable |

The six-bit pixel address allows the user to select any of the 64 reconstructed image pixels.

## 5. Hardware Output Assignments

| Output | Function |
|---|---|
| LED[7:0] | Reconstructed pixel value |
| LED[11:8] | Final received codeword syndrome |
| LED[12] | Final received codeword error detection status |
| LED[13] | Transmission busy |
| LED[14] | Transmission completed |
| LED[15] | Reserved, always zero |

Pixel and error-status outputs are masked until the transmission is completed.

## 6. Button Synchronization and Debouncing

The start button uses a two-stage synchronizer and a debounce counter to reduce metastability risk and reject mechanical button bouncing.

A single-clock-cycle start pulse is generated following a valid button press.

The default hardware debounce configuration is 1,000,000 clock cycles, corresponding to 10 ms at 100 MHz.

For behavioral simulation, the debounce parameter is reduced to eight clock cycles, corresponding to 80 ns.

## 7. Transmission Control

The FSM controller manages the complete image transmission process.

A valid start request is accepted only when the system is not busy and reset is inactive.

The transmission configuration is captured at the beginning of an operation. Subsequent changes to the error injection and correction switches do not modify the active transmission configuration.

The system processes all 64 image pixels before asserting the completion signal.

## 8. Operating Modes

| Mode | SW10 | SW11 | Error position |
|---|---:|---:|---:|
| Normal transmission | 0 | 1 | 0 |
| Corrupted transmission | 1 | 0 | 6 |
| Corrected transmission | 1 | 1 | 6 |

For the corrupted transmission test, Hamming codeword position 6 is inverted, producing a pixel error mask of 0x20.

## 9. Behavioral Simulation

The board-level hardware interface was verified using the `tb_nexys_a7_top.v` testbench in Vivado Simulator.

The verification covered normal operation, error injection, error correction, button handling, configuration stability, reset recovery and invalid error positions.

### 9.1 Test Results

| Test | Scenario | Original pixel matches | Result |
|---:|---|---|---|
| 1 | Power-on reset | N/A | PASS |
| 2 | Start button bouncing | N/A | PASS |
| 3 | Normal transmission | 64/64 | PASS |
| 4 | Corrupted transmission | 0/64 | PASS |
| 5 | Corrected transmission | 64/64 | PASS |
| 6 | Held start button | 64/64 | PASS |
| 7 | Start pressed while busy | 64/64 | PASS |
| 8 | Configuration stability | 64/64 | PASS |
| 9 | Reset during transmission | N/A | PASS |
| 10 | Restart after reset | 64/64 | PASS |
| 11 | Invalid error position 0 | 64/64 | PASS |
| 12 | Invalid error position 13 | 64/64 | PASS |
| 13 | Invalid error position 14 | 64/64 | PASS |
| 14 | Invalid error position 15 | 64/64 | PASS |

The corrupted transmission test passes because the observed corruption matches the expected error mask when correction is disabled.

### 9.2 Numerical Results

| Metric | Result |
|---|---:|
| Test scenarios | 14 |
| Passed scenarios | 14 |
| Total verification checks | 4351 |
| Passed checks | 4351 |
| Failed checks | 0 |
| Verification success rate | 100% |
| Accepted start pulses | 12 |
| Completed image transmissions | 11 |
| Pixels in completed image transmissions | 704 |
| Intentionally aborted transmissions | 1 |
| Simulation duration | 434.336 µs |

### 9.3 Image Recovery Results

| Operating mode | Matching pixels | Pixel recovery accuracy |
|---|---:|---:|
| Normal | 64/64 | 100% |
| Corrupted | 0/64 | 0% |
| Corrected | 64/64 | 100% |

The results demonstrate successful recovery of the original image following single-bit error injection at the tested codeword position.

## 10. Advanced Control Verification

### 10.1 Button Bouncing

Short button transitions are rejected without initiating an unintended transmission.

### 10.2 Held Start Button

Holding the start button generates only one accepted start request during the tested operation.

### 10.3 Start While Busy

Additional start requests are rejected while an image transmission is active.

### 10.4 Configuration Stability

The active error injection and correction configuration remains unchanged even when the external switches are modified during transmission.

### 10.5 Reset and Restart

Reset interrupts the active transmission and clears the control status. A subsequent valid start request successfully initiates a new image transmission.

### 10.6 Invalid Error Positions

Error positions 0, 13, 14 and 15 do not modify the Hamming codeword. All 64 original pixels are recovered in each tested invalid-position scenario.

## 11. FPGA Constraints

The Nexys A7 constraint file defines the physical pin assignments, appropriate I/O voltage standards and the 100 MHz input clock constraint.

The constraint file is prepared for synthesis and implementation.

Physical pin operation and implementation timing closure remain to be verified.

## 12. Relevant Project Files

| File | Purpose |
|---|---|
| rtl/fpga_top.v | Board-level hardware interface |
| rtl/button_debounce.v | Start button synchronization and debouncing |
| rtl/hamming_top.v | Integrated image transmission system |
| constraints/nexys_a7.xdc | FPGA pin and clock constraints |
| simulation/tb_nexys_a7_top.v | Hardware interface verification testbench |
| hardware_interface_simulation_log.txt | Archived simulation results |
| nexys_a7_interface.wcfg | Vivado waveform configuration |

## 13. Simulation Evidence

The hardware interface evidence directory contains 19 waveform and simulation screenshots, one waveform configuration file, the archived simulation log and this report.

The screenshots cover the main transmission modes and advanced control verification scenarios.

The archived simulation log was verified against the original Vivado log using matching SHA-256 file hashes.

### 13.1 Evidence Files

- hardware_interface_test_results.png
- hardware_interface_full_waveform.png
- normal_transmission_waveform 1.png
- normal_transmission_waveform 2.png
- corrupted_transmission_waveform 1.png
- corrupted_transmission_waveform 2.png
- corrected_transmission_waveform 1.png
- corrected_transmission_waveform 2.png
- power_on_reset_button_bounce.png
- held_start_button_waveform_1.png
- held_start_button_waveform_2.png
- start_while_busy_waveform_1.png
- start_while_busy_waveform_2.png
- configuration_stability_waveform_1.png
- configuration_stability_waveform_2.png
- reset_restart_waveform_1.png
- reset_restart_waveform_2.png
- invalid_error_positions_waveform_1.png
- invalid_error_positions_waveform_2.png

## 14. Limitations

- Behavioral simulation does not establish physical FPGA operation.
- Synthesis, implementation, timing analysis and bitstream generation remain pending.
- The hardware debounce interval is longer than the accelerated simulation interval.
- Physical metastability behavior cannot be established through behavioral simulation alone.
- Configuration switches should be stable before starting a transmission.
- Switch synchronization does not guarantee atomic capture of simultaneous multi-bit changes.
- The syndrome and error detection LEDs represent the final received codeword rather than the selected pixel or the entire image.
- Reset clears the control state and masks the LED outputs but does not erase the reconstructed image RAM.
- Holding the start button throughout reset and reset release has not been independently tested.
- Hamming(12,8) is designed for single-bit error correction and does not guarantee reliable correction of multiple-bit errors.

## 15. Conclusion

The FPGA hardware interface has been developed and successfully verified through behavioral simulation.

All 14 test scenarios and 4351 verification checks passed without failures.

The system demonstrated correct image transmission, single-bit error correction, button handling, configuration stability and reset recovery.

The design is ready to proceed to FPGA synthesis and implementation, subject to successful constraint validation, timing analysis and physical hardware verification.