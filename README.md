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

Python is used for image conversion, reconstruction, visualization and quantitative performance analysis.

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
    I --> J[Image RAM]
    J --> K[Recovered Image]
    K --> L[Python Image Analysis]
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
| Image processing | Python |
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

Physical testing was limited to selected pixels. Complete image recovery was verified through simulation.

Additional control testing and its limitations are documented in the hardware verification report.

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
|   `-- Image processing scripts
|
|-- docs/
|   |-- architecture/
|   |-- hamming12/
|   |-- modules/
|   |-- simulation_results/
|   |-- fpga_implementation/
|   `-- hardware_testing/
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
- Complete external interface timing verification is outside the baseline implementation scope.

## 20. Future Improvements

- Support larger grayscale and RGB images.
- Introduce configurable noise models.
- Implement extended Hamming or more advanced error correction codes.
- Investigate real-world communication channels.
- Extend host-based image transfer and visualization.
- Improve automated physical hardware verification.

## 21. Conclusion

The project demonstrates the integration of digital communication, error correction, image processing and FPGA-based hardware design.

The verified system successfully detects and corrects controlled single-bit transmission errors, achieving 100% image recovery accuracy for the reference simulation dataset.

FPGA implementation and selected physical hardware measurements demonstrate the practical feasibility of the proposed architecture.

---

**FPGA-Based Image Transmission and Error Correction**

An academic group project in Hardware Description Languages and Digital System Design.
