# FPGA-Based Image Transmission and Error Correction

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Vivado](https://img.shields.io/badge/Vivado-2026.2-orange)
![FPGA](https://img.shields.io/badge/FPGA-Nexys%20A7--100T-green)
![Python](https://img.shields.io/badge/Language-Python-yellow)
![Hamming](https://img.shields.io/badge/Hamming-12%2C8-purple)
![BPSK](https://img.shields.io/badge/Modulation-BPSK-red)

## 1. Project Overview

This project presents an FPGA-based digital image transmission and error correction system implemented using Verilog HDL on the Nexys A7-100T FPGA development board.

The system combines Hamming(12,8) error correction, Binary Phase Shift Keying (BPSK), controlled channel error injection, image memory modules and a Finite State Machine (FSM) controller.

An 8-bit grayscale image is transmitted through a digitally modeled communication channel. Single-bit errors are intentionally introduced to evaluate the effectiveness of the Hamming error correction mechanism.

Python is used for image conversion, reconstruction, visualization and quantitative performance analysis. The final design also transfers all 64 processed pixels to a computer through the onboard USB-UART bridge for physical image reconstruction.

## 2. Project Objectives

- Design and implement a Hamming(12,8) encoder and decoder.
- Implement digital BPSK modulation and demodulation.
- Introduce controlled transmission errors.
- Detect and correct single-bit errors.
- Implement image ROM and RAM modules.
- Coordinate image transmission using an FSM controller.
- Reconstruct and compare transmitted images.
- Evaluate image recovery accuracy, MSE and PSNR.
- Implement and verify the system on a physical FPGA.
- Transfer processed images to a computer through USB-UART and demonstrate all three operating modes.

## 3. System Architecture

```mermaid
flowchart TD
    A[Original Grayscale Image] --> B[Image ROM]
    B --> C[Hamming 12,8 Encoder]
    C --> D[BPSK Modulator]
    D --> E[Digital Channel and Error Injector]
    E --> F[BPSK Demodulator]
    F --> G[Hamming Decoder]
    F --> H[Uncorrected Data Extraction]
    G --> I[Correction Selection]
    H --> I
    I --> J[Dual-Port Image RAM]
    J --> K[LED Pixel Display]
    J --> U[UART Image Sender]
    U --> T[UART Transmitter]
    T --> V[USB-UART Bridge]
    V --> L[Python Image Receiver]
    L --> R[Reconstructed Image]
    M[FSM Controller] -.-> B
    M -.-> D
    M -.-> J
```

## 4. Technologies and Tools

| Component | Technology |
|---|---|
| Hardware description language | Verilog HDL |
| FPGA development software | AMD Vivado 2026.2 |
| FPGA development board | Digilent Nexys A7-100T |
| FPGA device | Artix-7 XC7A100T |
| System clock | 100 MHz |
| Image processing | Python, Pillow |
| Host serial communication | PySerial, USB-UART (115200 baud, 8N1) |
| Error correction | Hamming(12,8) |
| Modulation | BPSK |
| System control | Finite State Machine |
| Version control | Git and GitHub |

## 5. Hamming(12,8) Error Correction

Each 8-bit image pixel is encoded into a 12-bit Hamming codeword consisting of eight data bits and four parity bits.

### Codeword Structure

| Position | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Bit | P1 | P2 | D1 | P4 | D2 | D3 | D4 | P8 | D5 | D6 | D7 | D8 |

### Parity Equations

- P1 = D1 XOR D2 XOR D4 XOR D5 XOR D7
- P2 = D1 XOR D3 XOR D4 XOR D6 XOR D7
- P4 = D2 XOR D3 XOR D4 XOR D8
- P8 = D5 XOR D6 XOR D7 XOR D8

The decoder calculates a four-bit syndrome to identify the position of a single-bit error and correct the affected bit.

This implementation guarantees single-bit error correction, but does not guarantee correct recovery from multiple-bit errors.

## 6. BPSK Communication

Binary Phase Shift Keying represents binary information using two opposite carrier phases.

The digital carrier is represented using four samples per symbol.

- Binary 1: +1, 0, -1, 0
- Binary 0: -1, 0, +1, 0

Each 12-bit Hamming codeword requires 48 carrier samples.

The BPSK demodulator uses correlation to recover the transmitted binary information.

The communication channel is digitally modeled inside the FPGA rather than implemented as a physical wireless RF link.

## 7. Controlled Error Injection

The error injector introduces an error by reversing the carrier polarity at a selected symbol position.

- Error injection can be enabled or disabled.
- Valid error positions range from 1 to 12.
- Invalid positions do not introduce an error.
- Error correction can be enabled or disabled for comparison.

## 8. FSM Controller

The finite state machine coordinates the complete image transmission process.

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> READ_PIXEL: Start
    READ_PIXEL --> ENCODE
    ENCODE --> TX_START
    TX_START --> WAIT_RX: Transmission accepted
    WAIT_RX --> DECODE: Received codeword valid
    DECODE --> STORE_PIXEL
    STORE_PIXEL --> NEXT_PIXEL
    NEXT_PIXEL --> READ_PIXEL: More pixels
    NEXT_PIXEL --> IDLE: Image complete
```

## 9. Image Transmission Scenarios

The system supports three principal operating scenarios.

| Scenario | Error Injection | Error Correction |
|---|---|---|
| Normal transmission | Disabled | Enabled |
| Corrupted transmission | Enabled | Disabled |
| Corrected transmission | Enabled | Enabled |

The verified reference image contains 64 grayscale pixels arranged in an 8 x 8 image.

## 10. Image Reconstruction Results

![Image Comparison](data/images/image_comparison_figure.png)

### Image Recovery Performance

| Scenario | Matching Pixels | Accuracy | MSE | PSNR |
|---|---:|---:|---:|---:|
| Normal | 64/64 | 100% | 0 | Infinity |
| Corrupted | 0/64 | 0% | 1024 | 18.03 dB |
| Corrected | 64/64 | 100% | 0 | Infinity |

These results were obtained from the verified simulation dataset using controlled single-bit error injection at Hamming codeword position 6.

### Pixel Recovery Accuracy

![Accuracy Comparison](data/images/accuracy_comparison.png)

### Mean Squared Error

![MSE Comparison](data/images/mse_comparison.png)

### Peak Signal-to-Noise Ratio

![PSNR Comparison](data/images/psnr_comparison.png)

The corrected image achieved complete recovery of the original reference image under the tested single-bit error conditions.

## 11. Simulation and Verification

The system was verified using individual module testbenches, integrated image transmission testbenches and FPGA board-interface simulations.

| Verification Stage | Passed Checks | Failed Checks |
|---|---:|---:|
| Individual module verification | 58,951 | 0 |
| Integrated system verification | 16,842 | 0 |
| FPGA board-interface verification | 4,351 | 0 |
| Total | 80,144 | 0 |

The integrated system verification included 20 image transmission operations covering 1,280 pixels.

These figures represent recorded simulation checks, not independent image transmissions.

### Additional UART Verification

| Verification | Result |
|---|---|
| UART transmitter | PASS (test byte `0xA5`) |
| Dual-port image RAM | 258/258 checks passed |
| Full FPGA UART integration | 682/682 checks passed |
| Integration image packets | 3 |
| Integration pixels | 192 |
| Integration UART bytes | 198 |
| Integration errors | 0 |

These additional results are reported separately from the baseline totals above.

- [UART transmitter simulation](docs/simulation_results/uart/)
- [Dual-port RAM simulation](docs/simulation_results/image_ram_dual_port/)
- [UART integration simulation](docs/simulation_results/uart_integration/)

## 12. FPGA Implementation Results

The baseline switch-and-LED hardware design was synthesized, implemented and programmed onto the Nexys A7-100T FPGA.

### Post-Route Resource Utilization

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 126 | 63,400 | 0.20% |
| Slice Registers | 171 | 126,800 | 0.13% |
| Slices | 59 | 15,850 | 0.37% |
| Block RAM | 0 | 135 | 0% |
| DSP Blocks | 0 | 240 | 0% |
| Bonded IOBs | 31 | 210 | 14.76% |

### Timing Results

| Timing Parameter | Result |
|---|---:|
| Clock frequency | 100 MHz |
| Clock period | 10 ns |
| Worst Negative Slack (WNS) | +4.604 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.121 ns |
| Total Hold Slack (THS) | 0 ns |
| Routing errors | 0 |
| Default DRC violations | 0 |

All specified timing constraints were satisfied for the baseline implementation. External input and output delay limitations are documented in the implementation report.

### Final UART Implementation

The UART-enabled design was implemented using Vivado 2026.2 for device `xc7a100tcsg324-1`. The bitstream was generated successfully on December 8, 2026.

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 184 | 63,400 | 0.29% |
| Slice Registers | 236 | 126,800 | 0.19% |
| Slices | 83 | 15,850 | 0.52% |
| Block RAM Tiles | 0 | 135 | 0.00% |
| DSPs | 0 | 240 | 0.00% |
| Bonded IOBs | 32 | 210 | 15.24% |

The final utilization figures are from the post-placement report; the baseline figures above are post-route.

| Post-routing timing parameter | Result |
|---|---:|
| Clock frequency | 100 MHz |
| Clock period | 10 ns |
| WNS | +4.169 ns |
| TNS | 0.000 ns |
| WHS | +0.069 ns |
| THS | 0.000 ns |
| Setup failing endpoints | 0 |
| Hold failing endpoints | 0 |
| Fully routed nets | 382/382 |
| Routing errors | 0 |
| Default DRC violations | 0 |

All user-specified timing constraints were met. The timing report identifies 14 input ports and 16 output ports without specified external delays; complete external interface timing is therefore not verified.

The archived UART bitstream matches the Vivado workspace bitstream by SHA256. The exact identity of the bitstream programmed during the physical demonstration was not independently recorded.

- [Final UART bitstream](docs/fpga_implementation/uart_final/bitstream/fpga_top.bit)
- [SHA256 checksum](docs/fpga_implementation/uart_final/bitstream/sha256.txt)
- [Final implementation reports](docs/fpga_implementation/uart_final/reports/)
- [Synthesis and implementation logs](docs/fpga_implementation/uart_final/logs/)

## 13. Physical FPGA Demonstration

### Normal Transmission

![Normal Transmission](docs/hardware_testing/photos/normal_transmission_address_00.jpg)

### Corrupted Transmission

![Corrupted Transmission](docs/hardware_testing/photos/corrupted_transmission_address_00.jpg)

### Corrected Transmission

![Corrected Transmission](docs/hardware_testing/photos/corrected_transmission_address_00.jpg)

### Hardware Verification Results

| Mode | Tested Pixels | Passed | Failed |
|---|---:|---:|---:|
| Normal | 1 | 1 | 0 |
| Corrupted | 1 | 1 | 0 |
| Corrected | 7 | 7 | 0 |
| Total | 9 | 9 | 0 |

All nine selected physical pixel readback measurements matched their expected values.

The baseline LED-based physical testing covered selected pixels. Complete numerical image recovery was verified through simulation.

Additional control testing and its limitations are documented in the hardware verification report.

### Final USB-UART Image Demonstration

The final system transfers the processed image to a computer. Physical received-image evidence is available for all three operating modes.

| Normal | Corrupted | Corrected |
|---|---|---|
| ![Normal](docs/hardware_testing/uart/normal_image.png) | ![Corrupted](docs/hardware_testing/uart/corrupted_image.png) | ![Corrected](docs/hardware_testing/uart/corrected_image.png) |

These captures document physical image reception. The numerical accuracy, MSE and PSNR in Section 10 refer to simulation; a separate complete numerical comparison of the physical captures is not established here.

## 14. FPGA Input and Output Interface

### Switches and Buttons

| Input | Function |
|---|---|
| SW0-SW5 | Pixel read address |
| SW6-SW9 | Error position |
| SW10 | Error injection enable |
| SW11 | Error correction enable |
| SW12-SW15 | Unused in baseline design |
| BTNC | Start transmission |
| BTNU | Reset system |

### LEDs

| Output | Function |
|---|---|
| LED0-LED7 | Recovered pixel value |
| LED8-LED11 | Syndrome |
| LED12 | Error detected |
| LED13 | System busy |
| LED14 | Transmission complete |
| LED15 | Reserved |

The syndrome and error-detected indicators represent the final received codeword.

### USB-UART Output

The UART sender reads the processed image from dual-port RAM and sends a fixed-length frame through the onboard USB-UART bridge. New processing requests are blocked during UART transmission.

| Parameter | Value |
|---|---|
| Baud rate | 115200 |
| Serial format | 8 data bits, no parity, 1 stop bit (8N1) |
| Clock cycles per bit | 868 |
| Frame header | `AA 55` (hexadecimal) |
| Pixel payload | 64 bytes |
| Total frame | 66 bytes |
| Image format | 8 x 8, 8-bit grayscale |

RTL: [UART transmitter](rtl/uart_tx.v), [image UART sender](rtl/image_processing/image_uart_sender.v), [image RAM](rtl/image_processing/image_ram.v).

## 15. Repository Structure

```text
FPGA-Based-Image-Transmission-and-Error-Correction/
|
|-- rtl/
|   |-- Hamming encoder and decoder
|   |-- BPSK communication modules
|   |-- Error injector
|   |-- FSM controller
|   |-- Image memory modules
|   |-- UART transmitter and image sender
|   `-- FPGA integration modules
|
|-- simulation/
|   `-- Verilog testbenches
|
|-- constraints/
|   `-- FPGA pin and timing constraints
|
|-- data/
|   `-- Images, memory files and analysis results
|
|-- python/
|   |-- Image processing scripts
|   `-- receive_image.py
|
|-- docs/
|   |-- architecture/
|   |-- hamming12/
|   |-- modules/
|   |-- simulation_results/
|   |-- fpga_implementation/
|   |   `-- uart_final/ (bitstream, reports, logs)
|   `-- hardware_testing/
|       `-- uart/ (received images)
|
|-- archive/
|   `-- Legacy implementation files
|
|-- .gitignore
`-- README.md
```

## 16. Getting Started

### Clone the Repository

```bash
git clone https://github.com/govindijayasuriya/FPGA-Based-Image-Transmission-and-Error-Correction.git
```

### Simulation

1. Open AMD Vivado.
2. Create an RTL project.
3. Select the Nexys A7-100T FPGA device.
4. Add the required Verilog source files.
5. Add the relevant image memory initialization file.
6. Add the required simulation testbench.
7. Select the simulation top module.
8. Run behavioral simulation.
9. Examine the waveforms and verification results.

### FPGA Implementation

1. Add the Nexys A7 constraint file.
2. Select the FPGA top module.
3. Run synthesis.
4. Run implementation.
5. Review timing and resource utilization.
6. Generate the bitstream.
7. Connect the FPGA board through USB.
8. Open Vivado Hardware Manager.
9. Program the FPGA.
10. Perform the hardware demonstration.

### USB-UART Demonstration (Windows)

Program the board using the [UART-enabled bitstream](docs/fpga_implementation/uart_final/bitstream/fpga_top.bit). Identify the board's serial COM port in Windows Device Manager.

From the repository directory, install the dependencies:

```powershell
py -3 -m pip install pyserial pillow
```

Start the receiver before pressing BTNC:

```powershell
py -3 python/receive_image.py COM4
```

Replace `COM4` with the actual COM port.

| Mode | Switches ON |
|---|---|
| Normal | SW11 |
| Corrupted | SW7, SW8, SW10 |
| Corrected | SW7, SW8, SW10, SW11 |

Set all other switches OFF for these reference configurations. The corrupted and corrected modes select Hamming position 6.

Press and release BTNC and wait for the receiver to finish. It reconstructs the 8 x 8 image and enlarges it to 400 x 400 using nearest-neighbor scaling, saving `received_image.png` in the current working directory. If the viewer does not open automatically, use `Invoke-Item received_image.png` in PowerShell.

Rename or copy the output before the next run, because the receiver overwrites the same filename. Start the receiver again before each transmission.

## 17. Supporting Documentation

- [System Architecture](docs/architecture/system_architecture.md)
- [Module Interfaces](docs/architecture/module_interfaces.md)
- [Hamming Parity Equations](docs/hamming12/parity_equations.md)
- [Error Injector and BPSK Documentation](docs/error_injector_documentation.md)
- [FSM Controller](docs/modules/fsm_controller.md)
- [Image Processing Documentation](docs/image_processing_documentation.md)
- [Simulation Results](docs/simulation_results/)
- [FPGA Implementation Report](docs/fpga_implementation/fpga_implementation_report.md)
- [FPGA Programming Guide](docs/hardware_testing/fpga_programming_guide.md)
- [Hardware Verification Report](docs/hardware_testing/hardware_verification_report.md)
- [Hardware Testing Limitations](docs/hardware_testing/hardware_testing_limitations.md)

- [Final UART implementation evidence](docs/fpga_implementation/uart_final/)
- [Physical UART image captures](docs/hardware_testing/uart/)
- [Python serial receiver](python/receive_image.py)

## 18. Team Members

| Member | Main Responsibilities |
|---|---|
| GS | Project coordination, system integration, FSM, simulation and FPGA implementation |
| PJ | Image conversion, memory modules, image reconstruction and performance analysis |
| SS | Hamming encoder, decoder and error correction documentation |
| AH | BPSK communication, error injection and communication documentation |

All team members contributed to the development, verification, documentation and evaluation of the project.

## 19. Limitations

- Hamming(12,8) guarantees correction of single-bit errors only.
- The communication channel is digitally modeled.
- The verified reference dataset is an 8 x 8 grayscale image.
- Physical LED-based verification covers selected pixels.
- Complete external interface timing verification is outside the verified scope of both implementations.
- Physical UART captures demonstrate image reception; complete numerical recovery metrics are reported for simulation only.
- The fixed-length UART protocol has no additional packet checksum or retransmission mechanism.

## 20. Future Improvements

- Support larger grayscale and RGB images.
- Introduce configurable noise models.
- Implement extended Hamming or more advanced error correction codes.
- Investigate real-world communication channels.
- Extend the host interface to support variable image sizes, packet integrity checks and retransmission.
- Improve automated physical hardware verification.

## 21. Conclusion

The project demonstrates the integration of digital communication, error correction, image processing and FPGA-based hardware design.

The verified system successfully detects and corrects controlled single-bit transmission errors, achieving 100% image recovery accuracy for the reference simulation dataset.

FPGA implementation, selected LED-based hardware measurements and USB-UART image reception demonstrate the practical feasibility of the proposed architecture. The final design connects FPGA-based error correction and digital communication to computer-based image reconstruction.

---

**FPGA-Based Image Transmission and Error Correction**

An academic group project in Hardware Description Languages and Digital System Design.
