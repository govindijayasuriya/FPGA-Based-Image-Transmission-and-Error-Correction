# Physical FPGA Hardware Verification Report

## 1. Introduction

This report presents the physical hardware verification
of the FPGA-based Hamming(12,8) error correction and
BPSK image transmission system.

The objective was to demonstrate the functional operation
of the implemented system on the Digilent Nexys A7-100T
FPGA development board and compare selected physical
hardware outputs with previously obtained simulation results.

## 2. Hardware and Development Environment

| Parameter | Specification |
|---|---|
| FPGA board | Digilent Nexys A7-100T |
| Target FPGA device | xc7a100tcsg324-1 |
| Development software | Vivado 2026.2 |
| Hardware description language | Verilog HDL |
| System clock frequency | 100 MHz |
| Error correction | Hamming(12,8) |
| Modulation | Digital BPSK |
| Image resolution | 8 x 8 grayscale |
| Total image pixels | 64 |
| Pixel depth | 8 bits |
| Bitstream | fpga_top.bit |
| Implementation commit | e6aa908 |
| Hardware test date | December 8, 2026 |
| Tested by | GS (Govindi Shashmini) |

## 3. System Architecture

The implemented system consists of the following
functional components:

- Original image ROM.
- Hamming(12,8) encoder.
- BPSK modulator.
- Internal digital communication channel.
- Configurable single-bit error injector.
- BPSK demodulator.
- Hamming(12,8) decoder.
- Error correction selection logic.
- Reconstructed image RAM.
- Finite state machine controller.
- Button synchronization and debouncing.
- FPGA switch and LED interface.

The original image is stored in ROM. Each pixel is
encoded into a 12-bit Hamming codeword and transmitted
through the internal digital BPSK communication system.

A configurable error injector allows a selected bit
position to be corrupted.

The receiver demodulates the transmitted signal and
calculates the Hamming syndrome.

When correction is enabled, the identified single-bit
error is corrected before the reconstructed pixel is
stored in RAM.

The stored pixel values can be selected using the
physical FPGA switches and observed through the LEDs.

## 4. FPGA Implementation Summary

The FPGA design was synthesized, implemented and routed
before physical hardware testing.

| Parameter | Implementation result |
|---|---:|
| Slice LUTs | 126 |
| Slice registers | 171 |
| Occupied slices | 59 |
| Block RAM | 0 |
| DSP resources | 0 |
| Bonded IOBs | 31 |
| Worst negative slack | +4.604 ns |
| Worst hold slack | +0.121 ns |
| Total negative slack | 0 ns |
| Total hold slack | 0 ns |
| Routing errors | 0 |
| Default DRC violations | 0 |
| Bitstream generation | Successful |

The implemented design satisfied the specified internal
100 MHz timing constraints.

External input and output delay warnings were documented
during implementation because the board interface uses
human-operated switches, buttons and LEDs.

Detailed implementation results are available in the
[FPGA implementation report](../fpga_implementation/fpga_implementation_report.md).

## 5. FPGA Programming and Hardware Setup

The Nexys A7-100T board was connected to the development
computer using a USB programming connection.

The archived FPGA bitstream was verified before hardware
testing.

Bitstream SHA-256:

5BF5D2004BC19118041430AC80B8A83F0AE087D96EB93A8FEBD503227B7EFC69

The physical board produced functional outputs consistent
with the implemented system.

A Vivado programming screenshot was archived.

![FPGA programming evidence](screenshots/fpga_programming_success.png)

The screenshot contents and the exact programmed bitstream
have not been independently confirmed from the screenshot.

## 6. Hardware Input and Output Interface

### 6.1 Input controls

| Input | Function |
|---|---|
| BTNC | Start image transmission |
| BTNU | Reset system |
| SW0-SW5 | Select reconstructed pixel address |
| SW6-SW9 | Select error position |
| SW10 | Enable error injection |
| SW11 | Enable Hamming error correction |
| SW12-SW15 | Unused |

### 6.2 Output indicators

| Output | Function |
|---|---|
| LED0-LED7 | Reconstructed pixel value |
| LED8-LED11 | Hamming syndrome |
| LED12 | Error detected |
| LED13 | System busy |
| LED14 | Transmission completed |
| LED15 | Reserved output, normally OFF |

The syndrome and error detection indicators represent
the final received codeword rather than the currently
selected reconstructed pixel.

## 7. Hardware Testing Methodology

Three transmission modes were evaluated:

1. Normal transmission without error injection.
2. Corrupted transmission with correction disabled.
3. Corrupted transmission with correction enabled.

The error injector was configured to introduce a
single-bit error at Hamming codeword position 6.

For the implemented bit mapping, this changes pixel
bit 5 when error correction is disabled.

The expected corrupted pixel is therefore obtained
by XOR with hexadecimal 20.

Selected reconstructed pixel addresses were examined
using the physical output LEDs.

Photographs were collected as supporting evidence.

The expected results were compared with the observed
LED values and recorded in CSV files.

## 8. Normal Transmission Results

Configuration:

- Error injection disabled.
- Error correction enabled.
- Pixel address 0 selected.

| Parameter | Expected | Observed |
|---|---|---|
| Pixel hexadecimal | 42 | 42 |
| Pixel binary | 01000010 | 01000010 |
| Pixel decimal | 66 | 66 |
| Syndrome | 0 | 0 |
| Error detected | No | No |
| Full LED output | 0x4042 | 0x4042 |

Result: PASS for the selected pixel.

![Normal transmission](photos/normal_transmission_address_00.jpg)

The selected pixel was transmitted and recovered without
a change in its original value.

## 9. Corrupted Transmission Results

Configuration:

- Error injection enabled.
- Error position 6.
- Error correction disabled.
- Pixel address 0 selected.

| Parameter | Expected | Observed |
|---|---|---|
| Pixel hexadecimal | 62 | 62 |
| Pixel binary | 01100010 | 01100010 |
| Pixel decimal | 98 | 98 |
| Syndrome | 6 | 6 |
| Error detected | Yes | Yes |
| Full LED output | 0x5662 | 0x5662 |

Result: PASS for the selected corrupted output.

![Corrupted transmission](photos/corrupted_transmission_address_00.jpg)

The original pixel value of 66 changed to 98 because
of the injected single-bit error.

The expected corrupted output was produced while
Hamming error correction was disabled.

## 10. Corrected Transmission Results

Configuration:

- Error injection enabled.
- Error position 6.
- Error correction enabled.
- Pixel address 0 selected.

| Parameter | Expected | Observed |
|---|---|---|
| Pixel hexadecimal | 42 | 42 |
| Pixel binary | 01000010 | 01000010 |
| Pixel decimal | 66 | 66 |
| Syndrome | 6 | 6 |
| Error detected | Yes | Yes |
| Full LED output | 0x5642 | 0x5642 |

Result: PASS for the selected corrected output.

![Corrected transmission](photos/corrected_transmission_address_00.jpg)

The corrupted pixel was restored to its original value
using Hamming single-bit error correction.

The syndrome remains available as an indication of
the detected error.

## 11. Selected Pixel Readback Verification

Seven selected corrected pixel addresses were examined.

| Address | Expected Hex | Observed Hex | Decimal | Result |
|---:|---|---|---:|---|
| 0 | 42 | 42 | 66 | PASS |
| 1 | A9 | A9 | 169 | PASS |
| 2 | DA | DA | 218 | PASS |
| 7 | 5B | 5B | 91 | PASS |
| 16 | AB | AB | 171 | PASS |
| 32 | 90 | 90 | 144 | PASS |
| 63 | 85 | 85 | 133 | PASS |

All seven selected corrected pixels matched their
original grayscale values.

Photographic evidence:

- [Pixel address 00](photos/corrected_transmission_address_00.jpg)
- [Pixel address 01](photos/corrected_pixel_address_01.webp)
- [Pixel address 02](photos/corrected_pixel_address_02.webp)
- [Pixel address 07](photos/corrected_pixel_address_07.jpg)
- [Pixel address 16](photos/corrected_pixel_address_16.jpg)
- [Pixel address 32](photos/corrected_pixel_address_32.jpg)
- [Pixel address 63](photos/corrected_pixel_address_63.jpg)

Corrected-mode physical test coverage: 10.94%.

Selected corrected pixel recovery accuracy: 100%.

## 12. Physical Pixel Testing Statistics

| Mode | Total | Tested | Passed | Failed | Not tested |
|---|---:|---:|---:|---:|---:|
| Normal | 64 | 1 | 1 | 0 | 63 |
| Corrupted | 64 | 1 | 1 | 0 | 63 |
| Corrected | 64 | 7 | 7 | 0 | 57 |
| Total | 192 | 9 | 9 | 0 | 183 |

Primary pixel test pass rate:

9 / 9 x 100 = 100%.

Primary physical pixel test coverage:

9 / 192 x 100 = 4.69%.

An additional corrupted pixel observation at address
63 was recorded separately in the control test results.

The primary pixel statistics do not represent exhaustive
physical verification of the reconstructed image.

Detailed results:
[Hardware pixel test results](hardware_pixel_test_results.csv).

## 13. Advanced Hardware Control Verification

| Test | Result |
|---|---|
| Reset verification | PASS |
| Restart after reset | PASS |
| Repeated transmission initial attempt | FAIL |
| Repeated transmission retry | PASS |
| Invalid error position 0 | OUTPUT MATCH |
| Invalid error position 13 | OUTPUT MATCH |
| Invalid error position 14 | OUTPUT MATCH |
| Invalid error position 15 | OUTPUT MATCH |
| Readback address changes | PASS |
| Reserved LED15 verification | PASS |
| Final corrected transmission | PASS |
| Start while busy | NOT TESTED |
| Reset during transmission | NOT TESTED |
| Held start single pulse | NOT TESTED |
| Configuration stability during transmission | NOT TESTED |
| Button bounce rejection | NOT TESTED |

Control test record summary:

| Classification | Count |
|---|---:|
| PASS | 6 |
| FAIL | 1 |
| OUTPUT MATCH | 4 |
| NOT TESTED | 5 |
| Total | 16 |

The initial repeated-transmission attempt displayed
0x0000 instead of the expected 0x56A5.

The subsequent retry produced the expected output.

The root cause of the initial unexpected output
was not established.

Invalid error positions produced the expected output
of 0x4085. Individual transmission sequences were
not independently confirmed.

Supporting evidence:

- [Reset verification](photos/reset_verification.jpg)
- [Restart after reset](photos/restart_after_reset.jpg)
- [Repeated transmission retry](photos/repeated_transmission_verification.jpg)
- [Invalid position 0](photos/invalid_error_position_00.jpg)
- [Invalid position 13](photos/invalid_error_position_13.jpg)
- [Invalid position 14](photos/invalid_error_position_14.jpg)
- [Invalid position 15](photos/invalid_error_position_15.jpg)
- [Final control verification](photos/final_control_verification.jpg)

Detailed results:
[Hardware control test results](hardware_control_test_results.csv).

## 14. Simulation and Hardware Result Comparison

### 14.1 Full-image simulation results

| Metric | Normal | Corrupted | Corrected |
|---|---:|---:|---:|
| Total pixels | 64 | 64 | 64 |
| Matching original pixels | 64 | 0 | 64 |
| Pixel recovery accuracy (%) | 100 | 0 | 100 |
| MAE | 0 | 32 | 0 |
| MSE | 0 | 1024 | 0 |
| RMSE | 0 | 32 | 0 |
| PSNR (dB) | Infinity | 18.0278 | Infinity |

### 14.2 Selected physical hardware results

| Metric | Normal | Corrupted | Corrected |
|---|---:|---:|---:|
| Recorded tested pixels | 1 | 1 | 7 |
| Matching original pixels | 1 | 0 | 7 |
| Matching expected outputs | 1 | 1 | 7 |
| Tested pass rate (%) | 100 | 100 | 100 |
| Physical test coverage (%) | 1.56 | 1.56 | 10.94 |

The selected physical hardware outputs were consistent
with the corresponding simulation results.

The corrupted transmission passes its functional test
because the expected corrupted output was produced.

Full-image physical MAE, MSE, RMSE and PSNR were
not measured.

Simulation evidence:

![Simulation image comparison](../../data/images/image_comparison_figure.png)

![Simulation recovery accuracy](../../data/images/accuracy_comparison.png)

![Simulation MSE comparison](../../data/images/mse_comparison.png)

![Simulation PSNR comparison](../../data/images/psnr_comparison.png)

Source:
[Simulation image quality results](../../data/images/image_quality_results.csv).

## 15. Hardware Testing Limitations

The following limitations apply to the physical results:

- Selected pixel measurements rather than exhaustive readback.
- Overall primary pixel test coverage of 4.69%.
- Corrected-mode physical coverage of 10.94%.
- Manual visual LED interpretation.
- No full-image physical image quality measurements.
- One unexplained initial repeated-transmission failure.
- Invalid-position outputs verified without independently
  observing every transmission sequence.
- Five timing-sensitive control tests verified only in simulation.
- Exact programmed bitstream not independently confirmed.
- Programming screenshot contents not independently reviewed.
- Single-bit error correction capability.
- Internal digital BPSK communication rather than external RF.
- Final video editing and archiving pending.

Further details:
[Hardware testing limitations](hardware_testing_limitations.md).

## 16. Hardware Evidence and Supporting Documentation

The archived physical hardware evidence includes:

- 17 hardware photographs.
- 1 Vivado programming screenshot.
- Expected pixel results CSV.
- Actual hardware pixel results CSV.
- Hardware control test results CSV.
- Updated hardware testing checklist.
- Hardware testing limitations document.
- FPGA board reference.
- FPGA programming guide.

The hardware demonstration video was recorded but
final editing and archiving remain pending.

Supporting documents:

- [Expected pixel results](expected_pixel_results.csv)
- [Hardware pixel test results](hardware_pixel_test_results.csv)
- [Hardware control test results](hardware_control_test_results.csv)
- [Hardware testing checklist](hardware_testing_checklist.md)
- [Hardware testing limitations](hardware_testing_limitations.md)
- [FPGA board reference](fpga_board_reference.md)
- [FPGA programming guide](fpga_programming_guide.md)

## 17. Conclusion

The FPGA-based Hamming(12,8) error correction and
BPSK image transmission system demonstrated functional
operation on the Digilent Nexys A7-100T development board.

The selected original pixel value of 66 was corrupted
to 98 and subsequently restored to 66 through Hamming
single-bit error correction.

All nine primary recorded hardware pixel test cases
produced their expected outputs.

All seven selected corrected pixel addresses matched
their original grayscale pixel values.

The physical observations were consistent with the
previously completed full-image simulation results.

The hardware control tests demonstrated reset,
restart, selected address readback and repeated
transmission after a successful retry.

Overall result:

PASS - Selected functional hardware verification,
with documented limitations.

The results support the functional operation of the
implemented system within the completed test scope.

Exhaustive physical pixel verification, further
investigation of the initial transmission failure,
and final video archiving remain outstanding.
