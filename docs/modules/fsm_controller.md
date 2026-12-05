# FSM Controller - Technical Documentation

## 1. Introduction

The Finite State Machine (FSM) controller manages the
sequential processing of grayscale image pixels in the
FPGA-based reliable image transmission system.

It coordinates image memory access, Hamming(12,8)
encoding, BPSK transmission, reception, Hamming decoding
and reconstructed image storage.

The controller is responsible for control sequencing.
Encoding, modulation, demodulation and error correction
are performed by separate modules.

## 2. Design Information

| Parameter | Description |
|---|---|
| Module name | controller |
| Source file | rtl/controller.v |
| Design language | Verilog HDL |
| Target FPGA | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Development tool | Vivado 2026.2 |
| Clock frequency | 100 MHz |
| Clock period | 10 ns |
| Reset type | Active-high synchronous reset |
| Number of states | 8 |
| State register width | 3 bits |
| Pixel address width | 8 bits |
| Default pixel count | 256 |
| Default image dimensions | 16 x 16 |

## 3. Module Interface

### Input Signals

| Signal | Width | Description |
|---|---|---|
| clk | 1 bit | System clock |
| rst | 1 bit | Active-high synchronous reset |
| start | 1 bit | Start image processing request |
| tx_busy | 1 bit | BPSK transceiver busy indication |
| rx_valid | 1 bit | Received codeword valid indication |

### Output Signals

| Signal | Width | Description |
|---|---|---|
| pixel_addr | 8 bits | Current pixel memory address |
| tx_start | 1 bit | Start BPSK transmission |
| write_en | 1 bit | Enable reconstructed pixel storage |
| busy | 1 bit | Image processing in progress |
| done | 1 bit | Image processing completed |

### Parameter

LAST_PIXEL defines the final pixel address.

The number of pixels processed is LAST_PIXEL + 1.

| Configuration | LAST_PIXEL | Pixel count |
|---|---|---|
| Two-pixel test | 1 | 2 |
| Four-pixel test | 3 | 4 |
| 8 x 8 image | 63 | 64 |
| 16 x 16 image | 255 | 256 |

The 8 x 8 configuration is proposed for initial system
integration and has not yet been verified as a complete
image transmission system.

## 4. FSM State Definitions

| State | Binary encoding | Function |
|---|---|---|
| IDLE | 000 | Wait for a start request |
| READ_PIXEL | 001 | Allow synchronous image ROM access |
| ENCODE | 010 | Allow Hamming encoder output to settle |
| TX_START | 011 | Start transmission when transceiver is available |
| WAIT_RX | 100 | Wait for valid received codeword |
| DECODE | 101 | Allow Hamming decoder output to settle |
| STORE_PIXEL | 110 | Enable reconstructed pixel storage |
| NEXT_PIXEL | 111 | Advance address or complete operation |

## 5. State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> IDLE: start = 0
    IDLE --> READ_PIXEL: start = 1
    READ_PIXEL --> ENCODE
    ENCODE --> TX_START
    TX_START --> TX_START: tx_busy = 1
    TX_START --> WAIT_RX: tx_busy = 0
    WAIT_RX --> WAIT_RX: rx_valid = 0
    WAIT_RX --> DECODE: rx_valid = 1
    DECODE --> STORE_PIXEL
    STORE_PIXEL --> NEXT_PIXEL
    NEXT_PIXEL --> READ_PIXEL: More pixels remain
    NEXT_PIXEL --> IDLE: Final pixel completed
```

An active-high synchronous reset returns the controller
to IDLE, clears the pixel address and clears done.

## 6. Operating Sequence

1. The controller waits in IDLE.
2. A start request initializes the pixel address to zero.
3. READ_PIXEL allows the image ROM to provide the pixel.
4. ENCODE allows the Hamming encoder output to settle.
5. TX_START waits until the transceiver is available.
6. A transmission start request is generated.
7. WAIT_RX waits for the received codeword valid signal.
8. DECODE allows the decoder output to settle.
9. STORE_PIXEL enables writing the recovered pixel.
10. NEXT_PIXEL checks whether the final pixel is reached.
11. If more pixels remain, the address is incremented.
12. Otherwise, done is asserted and the FSM returns to IDLE.

## 7. Control Signal Behavior

### Transmission Start

tx_start is asserted when the controller is in TX_START
and the transceiver is not busy.

This prevents transmission requests from being issued
while the transceiver is unavailable.

### Memory Write Enable

write_en is asserted during STORE_PIXEL.

The reconstructed image RAM uses this signal to store
the recovered pixel at the current pixel address.

### Busy

busy is asserted whenever the controller is outside IDLE.

### Completion

done is asserted after the final pixel is processed.

It remains asserted until a new operation starts or
the controller is reset.

### Additional Start Requests

Start requests received while the controller is processing
an image are ignored. The external start interface should
provide a one-clock pulse to avoid unintended restarts.

## 8. Behavioral Simulation Verification

All independent FSM simulations were performed using
Vivado 2026.2 with a 100 MHz simulated clock.

### 8.1 Four-Pixel Behavioral Simulation

Testbench: simulation/tb_controller.v

Date: December 4, 2026

| Verification item | Result |
|---|---|
| Reset condition | PASS |
| Sequential pixel addressing | PASS |
| Transmission sequencing | PASS |
| Memory write sequencing | PASS |
| Completion detection | PASS |
| Return to IDLE | PASS |
| Transmission requests | 4 |
| Pixel write requests | 4 |
| Failures | 0 |
| Simulation duration | 2270 ns |

Transmission start times:

| Pixel address | Start time |
|---|---|
| 0 | 65 ns |
| 1 | 615 ns |
| 2 | 1165 ns |
| 3 | 1715 ns |

Final result: ALL TESTS PASSED.

### 8.2 Full 256-Pixel Behavioral Simulation

Testbench: simulation/tb_controller_256.v

| Verification item | Result |
|---|---|
| Compilation | PASS |
| Elaboration | PASS |
| Reset condition | PASS |
| Sequential pixel addressing | PASS |
| Transmission sequencing | PASS |
| Memory write sequencing | PASS |
| Final pixel completion | PASS |
| Return to IDLE | PASS |
| Expected transmission requests | 256 |
| Actual transmission requests | 256 |
| Expected pixel write requests | 256 |
| Actual pixel write requests | 256 |
| Failures | 0 |
| Simulation duration | 140870 ns |
| Simulation duration in microseconds | 140.87 us |

The controller successfully processed all pixel addresses
from 0 through 255 using the mock transceiver.

Final result: ALL TESTS PASSED.

### 8.3 Advanced Behavioral Simulation

Testbench: simulation/tb_controller_advanced.v

Date: December 5, 2026

| Test scenario | Passed checks | Result |
|---|---|---|
| Transceiver already busy | 7 | PASS |
| Delayed reception | 4 | PASS |
| Start request while busy | 6 | PASS |
| Restart after completion | 6 | PASS |
| Reset during transmission and recovery | 12 | PASS |
| Total | 35 | PASS |

| Measurement | Result |
|---|---|
| Total test scenarios | 5 |
| Total verification checks | 35 |
| Passed checks | 35 |
| Failed checks | 0 |
| Success rate | 100% |
| Simulation duration | 4626 ns |
| Simulation duration in microseconds | 4.626 us |

No controller modifications were required to pass
the advanced behavioral tests.

Final result: ALL ADVANCED TESTS PASSED.

## 9. Simulation Timing Analysis

The simulation clock frequency is 100 MHz.

Clock period:

    T = 1 / 100 MHz
      = 10 ns

The normal mock transceiver delay is 48 clock cycles.

    Mock delay = 48 x 10 ns
               = 480 ns

The observed interval between consecutive transmission
requests is 55 clock cycles.

    Transmission interval = 55 x 10 ns
                          = 550 ns

Using the four-pixel simulation duration as a reference,
the predicted 256-pixel simulation duration is:

    T256 = 2270 + (256 - 4) x 550
         = 140870 ns
         = 140.87 us

The actual 256-pixel simulation duration matches
the predicted simulation duration.

These measurements apply to the independent FSM
testbench configuration. Actual integrated system timing
may differ because the real BPSK transceiver has its
own transaction timing.

These results are behavioral simulation measurements,
not post-implementation timing or physical FPGA measurements.

## 10. Simulation Results Summary

| Simulation | Transmission requests | Write requests | Failures | Duration |
|---|---|---|---|---|
| Four-pixel | 4 | 4 | 0 | 2.270 us |
| 256-pixel | 256 | 256 | 0 | 140.870 us |
| Advanced | Multiple scenarios | Multiple scenarios | 0 | 4.626 us |

All three independent behavioral simulations passed.

The advanced simulation additionally passed all
35 verification checks across five test scenarios.

## 11. Simulation Evidence

### Four-Pixel Simulation

- [Results](../simulation_results/fsm/fsm_4pixel_results.txt)
- [Waveform](../simulation_results/fsm/fsm_4pixel_waveform.png)
- [Console](../simulation_results/fsm/fsm_4pixel_console.png)
- [Waveform configuration](../simulation_results/fsm/fsm_4pixel_waveform.wcfg)

### 256-Pixel Simulation

- [Results](../simulation_results/fsm/fsm_256pixel_results.txt)
- [Waveform](../simulation_results/fsm/fsm_256pixel_waveform.png)
- [Console](../simulation_results/fsm/fsm_256pixel_console.png)
- [Waveform configuration](../simulation_results/fsm/fsm_256pixel_waveform.wcfg)

### Advanced Simulation

- [Results](../simulation_results/fsm/fsm_advanced_results.txt)
- [Waveform](../simulation_results/fsm/fsm_advanced_waveform.png)
- [Console](../simulation_results/fsm/fsm_advanced_console.png)
- [Additional console evidence](../simulation_results/fsm/fsm_advanced_console%202.png)
- [Waveform configuration](../simulation_results/fsm/fsm_advanced_waveform.wcfg)

## 12. Current Limitations

- The BPSK transceiver is represented by a testbench model
  during independent FSM verification.
- Actual image pixel values are not verified by these tests.
- Actual BPSK modulation and demodulation are not tested.
- Hamming encoding and error correction are not tested
  as part of these independent FSM simulations.
- Reset during STORE_PIXEL has not been tested.
- write_en is not explicitly gated by reset. A RAM write
  may occur on a reset edge during STORE_PIXEL.
- The controller has no reception timeout. It remains in
  WAIT_RX if rx_valid never arrives.
- Complete image transmission and reconstruction
  verification remain pending.
- Integrated FPGA synthesis, implementation and physical
  hardware verification remain pending.

## 13. Integration Requirements

The controller must be connected to the following modules:

- Image ROM
- Hamming(12,8) encoder
- BPSK transceiver
- Hamming(12,8) decoder
- Reconstructed image RAM

The pixel address width and LAST_PIXEL parameter must
match the selected image memory configuration.

The BPSK transceiver must accept a transmission request
when available and generate a valid reception indication
after processing the received codeword.

The memory interfaces, reset behavior and handshake timing
must be verified during complete system integration.

## 14. Conclusion

The FSM controller has been successfully implemented
and independently verified through three behavioral
simulations.

The controller correctly sequences pixel addresses,
transmission requests, memory write requests and
completion detection under the tested conditions.

The advanced simulation confirms handling of transceiver
unavailability, delayed reception, additional start
requests, repeated operations and reset recovery.

The controller is ready for system integration, subject
to interface compatibility and integrated verification.

