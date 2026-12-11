# FPGA Implementation and Verification Report

## Hamming(12,8) Error Correction and BPSK-Based Image Transmission System

**Project Phase:** Phase 13 — FPGA Synthesis, Implementation and Bitstream Generation  
**Target Board:** Digilent Nexys A7-100T  
**Development Tool:** AMD Vivado 2026.2  
**Implementation Date:** December 7–8, 2026  
**Development Branch:** feature/fpga-hardware  

---

## 1. Objective

The objective of this phase was to synthesize and implement the integrated Hamming(12,8) error correction and BPSK-based image transmission system on the Nexys A7-100T FPGA.

This phase focused on converting the verified Verilog RTL design into a physically implemented FPGA circuit, evaluating hardware resource utilization, verifying timing requirements, checking design rule compliance, and generating a valid FPGA programming bitstream.

The main objectives were:

- Integrate the image processing and FPGA hardware interface developments.
- Verify the complete RTL design and FPGA constraints.
- Perform logic synthesis.
- Analyze synthesis warnings and hardware resource utilization.
- Perform placement and routing.
- Verify setup, hold and pulse width timing requirements.
- Perform design rule and methodology checks.
- Generate the FPGA programming bitstream.
- Archive implementation evidence and verify file integrity.
- Prepare the system for physical FPGA testing.

## 2. Development Environment

| Parameter | Specification |
|---|---|
| FPGA board | Digilent Nexys A7-100T |
| FPGA family | AMD Xilinx Artix-7 |
| Target device | xc7a100tcsg324-1 |
| Development software | Vivado 2026.2 |
| Hardware description language | Verilog HDL |
| Design top module | fpga_top |
| Simulation top module | tb_nexys_a7_top |
| System clock frequency | 100 MHz |
| Clock period | 10 ns |
| Image resolution | 8 × 8 pixels |
| Pixel representation | 8-bit grayscale |
| Error correction scheme | Hamming(12,8) |
| Modulation scheme | Digital BPSK |
| Version control | Git and GitHub |

## 3. System Architecture

The implemented system integrates image storage, Hamming encoding, BPSK modulation and demodulation, controlled error injection, Hamming decoding, image reconstruction and FPGA hardware interfacing.

### 3.1 System Data Flow

```text
Original Image ROM
        |
        v
Hamming(12,8) Encoder
        |
        v
BPSK Modulator
        |
        v
Digital Communication Channel
        |
        v
BPSK Demodulator
        |
        v
Controlled Bit Error Injection
        |
        v
Hamming(12,8) Decoder
        |
        v
Corrected / Uncorrected Pixel Selection
        |
        v
Reconstructed Image RAM
        |
        v
FPGA LED Display
```

The finite state machine coordinates pixel processing, transmission, reception, decoding and reconstructed image storage.

The communication system is implemented digitally within the FPGA. It does not require an external analog radio-frequency communication channel for this implementation.

### 3.2 Main RTL Modules

| Module | Function |
|---|---|
| fpga_top.v | Board-level hardware interface |
| button_debounce.v | Push-button synchronization and debouncing |
| hamming_top.v | Integrated image transmission system |
| controller.v | Finite state machine controller |
| hamming_encoder.v | Hamming(12,8) encoding |
| hamming_decoder.v | Syndrome calculation and single-bit correction |
| bpsk_modulator.v | Digital BPSK modulation |
| bpsk_demodulator.v | Digital BPSK demodulation |
| bpsk_channel.v | Digital communication channel |
| bpsk_transceiver.v | Transmission and reception coordination |
| error_injector.v | Controlled single-bit error injection |
| image_rom.v | Original grayscale image storage |
| image_ram.v | Reconstructed image storage |

The original image is initialized using the image_8x8.mem memory initialization file.

### 3.3 Synthesized Architecture

![Synthesized design schematic](screenshots/synthesized_design_schematic.png)

*Figure 1 — Synthesized FPGA design schematic.*

## 4. Repository Integration

The image processing developments completed in Phase 11 were integrated with the FPGA hardware interface developed in Phase 12.

The integration was performed on the feature/fpga-hardware branch.

| Development milestone | Commit |
|---|---|
| Phase 11 image transmission branch merge | faa5cde |
| Phase 12 hardware interface completion | ea3851b |
| Phase 11 and Phase 12 integration | ba4e670 |

The integration included Python image processing scripts, reconstructed images, comparison figures, image quality metrics and technical documentation.

Post-merge verification confirmed that the hardware RTL files, simulation files, FPGA constraints and memory initialization files were unchanged by the image processing merge.

Therefore, the previously verified hardware interface functionality was preserved.

### 4.1 Image Processing Results

The following results were obtained from the simulated image transmission outputs.

| Metric | No Error | Uncorrected | Corrected |
|---|---:|---:|---:|
| Matching pixels | 64 | 0 | 64 |
| Total pixels | 64 | 64 | 64 |
| Pixel recovery accuracy | 100% | 0% | 100% |
| MAE | 0 | 32 | 0 |
| MSE | 0 | 1024 | 0 |
| RMSE | 0 | 32 | 0 |
| PSNR | Infinity | 18.0278 dB | Infinity |

The uncorrected scenario used a controlled error at Hamming codeword position 6, producing a change in pixel bit 5.

The corrected scenario achieved complete recovery of the original image for this single-bit error configuration.

These results represent simulation-based image recovery and are not physical FPGA measurement results.

## 5. FPGA Hardware Configuration

### 5.1 Input Assignments

| FPGA input | Function |
|---|---|
| clk | 100 MHz system clock |
| btnC | Start image transmission |
| btnU | System reset |
| sw[5:0] | Reconstructed pixel read address |
| sw[9:6] | Error injection position |
| sw[10] | Error injection enable |
| sw[11] | Error correction enable |

### 5.2 Output Assignments

| FPGA output | Function |
|---|---|
| led[7:0] | Reconstructed pixel value |
| led[11:8] | Syndrome of the final processed codeword |
| led[12] | Error detection status of the final processed codeword |
| led[13] | System busy status |
| led[14] | Transmission completion status |
| led[15] | Reserved output, fixed at logic zero |

The reconstructed pixel and error status outputs are masked until the image transmission operation completes.

### 5.3 Operating Modes

| Mode | Error Enable | Correction Enable | Error Position |
|---|---:|---:|---:|
| Normal transmission | 0 | 1 | Not applicable |
| Corrupted transmission | 1 | 0 | 6 |
| Corrected transmission | 1 | 1 | 6 |

For the first image pixel, the expected values are:

| Mode | Expected Pixel | Expected Syndrome |
|---|---|---|
| Normal | 0x42 | 0 |
| Corrupted | 0x62 | 6 |
| Corrected | 0x42 | 6 |

The syndrome remains available after correction because it represents the detected error in the received codeword.

### 5.4 Input Synchronization and Debouncing

The hardware interface includes synchronization registers for asynchronous switch and push-button inputs.

The default push-button debounce interval is 1,000,000 clock cycles.

At a clock frequency of 100 MHz:

Debounce interval = 1,000,000 × 10 ns = 10 ms.

A single start pulse is generated following a valid debounced button press.

The transmission configuration is captured when a new operation begins, preventing subsequent switch changes from modifying the active transmission configuration.

### 5.5 Previous Hardware Interface Verification

Before synthesis and implementation, the hardware interface was verified using behavioral simulation.

| Verification parameter | Result |
|---|---:|
| Test scenarios | 14 |
| Accepted transmission starts | 12 |
| Completed image operations | 11 |
| Pixels verified in completed operations | 704 |
| Passed checks | 4351 |
| Failed checks | 0 |

The tests covered normal transmission, corrupted transmission, corrected transmission, button bouncing, held start button operation, start requests during busy operation, configuration stability, reset and restart, and invalid error injection positions.

## 6. Synthesis Results

Logic synthesis was performed using the Vivado synthesis engine with the fpga_top module as the design top.

The target FPGA device was xc7a100tcsg324-1.

The synthesis process successfully converted the Verilog RTL design into a technology-mapped FPGA netlist.

| Parameter | Result |
|---|---|
| Synthesis status | Complete |
| Progress | 100% |
| Warnings | 3 |
| Critical warnings | 0 |
| Errors | 0 |

The synthesis process also confirmed that the image memory initialization file was successfully read.

The original image ROM was implemented using LUT-based logic, while the reconstructed image RAM was implemented using distributed memory resources.

No dedicated block RAM or DSP resources were required.

### 6.1 Synthesized Resource Utilization

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 129 | 63400 | 0.20% |
| LUT as Logic | 117 | 63400 | 0.18% |
| LUT as Memory | 12 | 19000 | 0.06% |
| Slice Registers | 171 | 126800 | 0.13% |
| Block RAM Tiles | 0 | 135 | 0.00% |
| DSP | 0 | 240 | 0.00% |
| Bonded IOB | 31 | 210 | 14.76% |
| BUFGCTRL | 1 | 32 | 3.13% |

![Synthesized resource utilization](screenshots/synthesized_resource_utilization.png)

*Figure 2 — FPGA resource utilization after synthesis.*

### 6.2 Finite State Machine Synthesis

Vivado inferred a one-hot encoding implementation for the eight-state transmission controller.

| State | Function |
|---|---|
| IDLE | Wait for a valid start request |
| READ_PIXEL | Read the original image pixel |
| ENCODE | Perform Hamming encoding |
| TX_START | Initiate BPSK transmission |
| WAIT_RX | Wait for received codeword |
| DECODE | Perform decoding and error correction |
| STORE_PIXEL | Store the reconstructed pixel |
| NEXT_PIXEL | Advance to the next pixel or finish |

One-hot encoding represents each state using a dedicated state bit and can simplify state transition logic.

## 7. Synthesis Warning Analysis

Three warnings were reported during synthesis.

### 7.1 Internal Register Optimization

Warning identifier: Synth 8-3936.

Vivado reported that the internal corrected_reg signal in the Hamming decoder was trimmed from 12 bits to 10 bits.

This warning is consistent with synthesis removing internal bits that are not required by the implemented output logic.

The optimization does not indicate that the Hamming(12,8) communication codeword has been reduced to 10 bits.

The exact optimized internal bits were not independently identified.

### 7.2 Constant LED Output

Warning identifier: Synth 8-3917.

Vivado reported that led[15] was driven by a constant logic zero.

This warning appeared twice during synthesis.

The behavior is intentional because LED 15 is reserved and is explicitly assigned logic zero in the board-level design.

### 7.3 Warning Assessment

The three synthesis warnings were reviewed and were not considered blockers for the intended implementation.

No RTL modifications were made solely to remove these warnings.

## 8. Constraint Verification and Corrective Action

### 8.1 Initial Constraint Issue

During the initial synthesized design inspection, the timing analysis identified a significant constraint configuration issue.

The initial results showed:

- No active system clock.
- 506 unconstrained internal timing endpoints.
- Missing clock package pin assignment.
- FPGA I/O properties that did not reflect the intended constraint configuration.

Although the nexys_a7.xdc file was present in the Vivado project and marked for use during synthesis and implementation, its IS_ENABLED property was set to false.

Consequently, the constraints were not applied to the initial synthesized design.

### 8.2 Corrective Action

The constraint file was enabled using the following Vivado Tcl command:

```tcl
set_property IS_ENABLED true [get_files *nexys_a7.xdc]
```

The constraint compilation order was checked to confirm that the XDC file was active during synthesis and implementation.

The synthesis run was reset and executed again.

No modifications to the XDC source contents were required to resolve this issue.

### 8.3 Post-Correction Verification

| Parameter | Before Correction | After Correction |
|---|---|---|
| XDC enabled | No | Yes |
| Active clocks | 0 | 1 |
| System clock | Undefined | sys_clk |
| Clock period | Undefined | 10 ns |
| Clock frequency | Undefined | 100 MHz |
| Clock package pin | Unassigned | E3 |
| Clock I/O standard | LVCMOS18 | LVCMOS33 |
| Unconstrained internal endpoints | 506 | 0 |

All 31 required FPGA I/O signals were assigned to package pins.

The I/O standards were configured according to the intended Nexys A7 pin assignments, including LVCMOS18 for switches 8 and 9 and LVCMOS33 for the remaining assigned signals.

This corrective action ensured that the final implementation was performed using the intended physical and timing constraints.

## 9. Implementation and Routing Results

Following successful synthesis and constraint verification, the Vivado implementation process was executed.

The implementation process included design optimization, placement, physical optimization and routing.

The implementation completed successfully on December 8, 2026.

| Parameter | Result |
|---|---|
| Implementation status | route_design Complete! |
| Implementation progress | 100% |
| Logical nets | 426 |
| Nets not requiring routing | 135 |
| Routable nets | 291 |
| Fully routed nets | 291 |
| Routing errors | 0 |

All nets requiring routing were successfully routed.

The routing completion percentage was:

Routing completion = (291 / 291) × 100 = 100%.

Of the 135 nets not requiring routing, 131 were internally routed and four had no loads.

The exact identities of the four unloaded nets were not independently investigated.

No matching warning or error messages were found during the archived implementation run log search.

![Implemented FPGA device layout](screenshots/implemented_device_layout.png)

*Figure 3 — Physically placed and routed FPGA design.*

## 10. Post-Route Timing Analysis

Post-route timing analysis was performed using the final implemented design.

The system was constrained to operate at a clock frequency of 100 MHz, corresponding to a clock period of 10 ns.

### 10.1 Timing Summary

| Timing Parameter | Result |
|---|---:|
| Worst Negative Slack (WNS) | +4.604 ns |
| Total Negative Slack (TNS) | 0.000 ns |
| Setup failing endpoints | 0 |
| Total setup endpoints | 491 |
| Worst Hold Slack (WHS) | +0.121 ns |
| Total Hold Slack (THS) | 0.000 ns |
| Hold failing endpoints | 0 |
| Total hold endpoints | 491 |
| Worst Pulse Width Slack (WPWS) | +3.750 ns |
| Total Pulse Width Slack (TPWS) | 0.000 ns |
| Pulse width failing endpoints | 0 |
| Total pulse width endpoints | 184 |

All analyzed setup, hold and pulse width timing requirements were satisfied.

Vivado reported that all user-specified timing constraints were met.

![Implemented timing summary](screenshots/implemented_timing_summary.png)

*Figure 4 — Final post-route timing summary.*

### 10.2 Critical Setup Path

The critical setup timing path was identified between a received BPSK codeword register and the reconstructed image RAM.

| Parameter | Result |
|---|---:|
| Timing requirement | 10.000 ns |
| Data path delay | 5.010 ns |
| Logic delay | 1.180 ns |
| Routing delay | 3.830 ns |
| Logic delay contribution | 23.555% |
| Routing delay contribution | 76.445% |
| Logic levels | 4 |
| Setup slack | +4.604 ns |

The positive setup slack confirms that the critical analyzed setup path satisfies the specified clock timing requirement.

### 10.3 Critical Hold Path

The critical hold timing path was identified between two switch synchronization registers.

| Parameter | Result |
|---|---:|
| Data path delay | 0.197 ns |
| Logic delay | 0.141 ns |
| Routing delay | 0.056 ns |
| Logic levels | 0 |
| Hold slack | +0.121 ns |

The positive hold slack confirms that the analyzed hold timing requirement was satisfied.

### 10.4 Synthesis and Implementation Timing Comparison

| Timing Parameter | After Synthesis | After Implementation |
|---|---:|---:|
| WNS | +5.272 ns | +4.604 ns |
| WHS | +0.045 ns | +0.121 ns |
| WPWS | +3.750 ns | +3.750 ns |
| TNS | 0.000 ns | 0.000 ns |
| THS | 0.000 ns | 0.000 ns |

The setup timing margin decreased by 0.668 ns after physical implementation, while the hold timing margin improved by 0.076 ns.

Both timing margins remained positive.

The final results demonstrate timing closure for the analyzed paths under the specified 100 MHz clock constraint.

They do not establish the maximum possible operating frequency of the design.

## 11. Final FPGA Resource Utilization

### 11.1 Implemented Resource Utilization

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 126 | 63400 | 0.20% |
| LUT as Logic | 114 | 63400 | 0.18% |
| LUT as Memory | 12 | 19000 | 0.06% |
| Slice Registers | 171 | 126800 | 0.13% |
| Occupied Slices | 59 | 15850 | 0.37% |
| Block RAM Tiles | 0 | 135 | 0.00% |
| DSP | 0 | 240 | 0.00% |
| Bonded IOB | 31 | 210 | 14.76% |
| BUFGCTRL | 1 | 32 | 3.13% |

![Implemented resource utilization](screenshots/implemented_resource_utilization.png)

*Figure 5 — Final FPGA resource utilization after implementation.*

### 11.2 Synthesis and Implementation Comparison

| Resource | Synthesis | Implementation | Change |
|---|---:|---:|---:|
| Slice LUTs | 129 | 126 | -3 |
| LUT as Logic | 117 | 114 | -3 |
| LUT as Memory | 12 | 12 | 0 |
| Slice Registers | 171 | 171 | 0 |
| Block RAM | 0 | 0 | 0 |
| DSP | 0 | 0 | 0 |
| Bonded IOB | 31 | 31 | 0 |

The reduction in LUT utilization was:

LUT reduction = ((129 - 126) / 129) × 100 = 2.33%.

The implementation process reduced the total LUT count by three while maintaining the same number of registers and memory LUTs.

### 11.3 Hierarchical Resource Utilization

| Design Hierarchy | Total LUTs | Logic LUTs | Memory LUTs | Flip-Flops |
|---|---:|---:|---:|---:|
| fpga_top | 126 | 114 | 12 | 171 |
| fpga_top exclusive logic | 16 | 16 | 0 | 47 |
| system_inst (hamming_top) | 102 | 90 | 12 | 100 |
| transceiver_inst (bpsk_transceiver) | 57 | 57 | 0 | 61 |

The hierarchical resource counts include nested modules and must not be added together as independent resource totals.

The BPSK transceiver accounts for approximately 45.24% of the reported total implemented LUT count.

### 11.4 Memory Resource Analysis

The original image contains 64 grayscale pixels, with each pixel represented using eight bits.

Total image storage = 64 × 8 = 512 bits.

The reconstructed image RAM also requires 512 bits of logical storage.

The small image size allows the design to use LUT-based ROM and distributed RAM instead of dedicated block RAM resources.

### 11.5 Resource Efficiency

The implemented system occupies approximately 0.20% of the available slice LUTs and 0.13% of the available slice registers.

These results demonstrate that the current 8 × 8 image transmission design requires only a small portion of the target FPGA's available logic resources.

The low utilization provides potential capacity for future system expansion. However, larger images may require changes to memory architecture, addressing and transmission control.

## 12. Design Rule Checks and Methodology Analysis

### 12.1 Default Design Rule Check

The default design rule check was executed on the routed design.

| Parameter | Result |
|---|---|
| DRC execution | Successful |
| DRC violations | 0 |
| Configuration voltage | 3.3 V |
| CFGBVS | VCCO |

![Implemented DRC results](screenshots/implemented_drc_results.png)

*Figure 6 — Final design rule check results.*

### 12.2 Bitstream-Specific Design Rule Check

The bitstream-specific DRC rule deck was executed before bitstream generation.

```tcl
report_drc -ruledeck bitstream_checks
```

The check completed successfully with zero reported violations.

### 12.3 Methodology Warnings

The methodology report identified 30 TIMING-18 warnings associated with missing external input or output delay constraints.

| Warning Category | Number |
|---|---:|
| Missing input delay constraints | 14 |
| Missing output delay constraints | 16 |
| Total methodology warnings | 30 |

The input warnings correspond to the two push-buttons and twelve switches.

The output warnings correspond to the sixteen LED outputs, including the reserved constant LED output.

The timing coverage report separately identified 14 inputs and 15 outputs without external delay constraints. The difference is associated with the reserved constant LED output.

### 12.4 Engineering Assessment

The push-buttons and switches are human-operated asynchronous inputs, while the LEDs are visual indicators rather than synchronous external receiving devices.

Consequently, conventional external input and output delay constraints referenced to an external synchronous interface are not directly applicable to the intended standalone board operation.

Arbitrary external delay values were not introduced merely to eliminate the warnings.

The warnings were retained and documented rather than suppressed.

The final timing coverage checks confirmed:

- Zero internal endpoints without a clock.
- Zero unconstrained internal timing endpoints.
- Zero analyzed setup timing failures.
- Zero analyzed hold timing failures.
- Zero analyzed pulse width timing failures.

These results confirm internal timing closure under the applied clock constraints. They do not independently establish asynchronous input safety or physical board behavior.

## 13. Bitstream Generation

Following successful implementation, timing verification and design rule checks, the FPGA programming bitstream was generated.

| Parameter | Result |
|---|---|
| Bitstream filename | fpga_top.bit |
| Generation status | write_bitstream Complete! |
| Progress | 100% |
| File size | 3825909 bytes |
| Generation date | December 8, 2026 |
| Generation time | Approximately 12:33 AM |
| Bitstream integrity | Verified |

![Bitstream generation success](screenshots/bitstream_generation_success.png)

*Figure 7 — Successful FPGA programming bitstream generation.*

### 13.1 SHA256 Checksum

The generated bitstream was verified using the SHA256 hashing algorithm.

```text
5BF5D2004BC19118041430AC80B8A83F0AE087D96EB93A8FEBD503227B7EFC69
```

The bitstream and its checksum were archived in the bitstream directory.

The archived bitstream was compared with the original Vivado-generated file, and both SHA256 hashes were identical.

The generated bitstream is intended for programming the Nexys A7-100T FPGA during the physical hardware testing phase.

## 14. Evidence Archiving and Integrity Verification

All relevant implementation evidence was organized under the docs/fpga_implementation directory.

### 14.1 Evidence Directory Structure

```text
docs/fpga_implementation/
|
|-- synthesis/
|   |-- synthesis_run.log
|   |-- synthesis_utilization.rpt
|
|-- implementation/
|   |-- bitstream_drc.rpt
|   |-- final_clock_summary.rpt
|   |-- final_hierarchical_utilization.rpt
|   |-- final_methodology.rpt
|   |-- final_routed_utilization.rpt
|   |-- final_timing_coverage.rpt
|   |-- final_timing_summary.rpt
|   |-- fpga_top_bus_skew_routed.rpt
|   |-- fpga_top_clock_utilization_routed.rpt
|   |-- fpga_top_control_sets_placed.rpt
|   |-- fpga_top_drc_routed.rpt
|   |-- fpga_top_io_placed.rpt
|   |-- fpga_top_methodology_drc_routed.rpt
|   |-- fpga_top_power_routed.rpt
|   |-- fpga_top_route_status.rpt
|   |-- fpga_top_timing_summary_routed.rpt
|   |-- fpga_top_utilization_placed.rpt
|   |-- implementation_run.log
|
|-- screenshots/
|   |-- bitstream_generation_success.png
|   |-- implemented_device_layout.png
|   |-- implemented_drc_results.png
|   |-- implemented_resource_utilization.png
|   |-- implemented_timing_summary.png
|   |-- synthesized_design_schematic.png
|   |-- synthesized_resource_utilization.png
|
|-- bitstream/
|   |-- fpga_top.bit
|   |-- fpga_top.sha256
|
|-- fpga_implementation_report.md
```

### 14.2 Evidence File Count

Before creating this technical report, the following evidence files were archived:

| Directory | Number of Files |
|---|---:|
| Synthesis | 2 |
| Implementation | 18 |
| Screenshots | 7 |
| Bitstream | 2 |
| Total evidence files | 29 |

Including this technical report, the directory is expected to contain 30 files.

### 14.3 Integrity Verification Results

SHA256 checksum comparisons were performed on the copied synthesis reports, implementation reports, run logs and programming bitstream.

| Verification Parameter | Result |
|---|---:|
| Source-to-archive checksum comparisons | 14 |
| Passed comparisons | 14 |
| Failed comparisons | 0 |
| Empty archived evidence files | 0 |
| Expected evidence files present | 29/29 |

All copied files included in the checksum comparison matched their original source files.

The seven additionally generated implementation reports and seven screenshots were verified for file presence and non-zero file size. Their contents were not independently revalidated during the checksum verification process.

### 14.4 Principal Evidence References

- [Synthesis run log](synthesis/synthesis_run.log)
- [Synthesis resource utilization](synthesis/synthesis_utilization.rpt)
- [Implementation run log](implementation/implementation_run.log)
- [Final timing summary](implementation/final_timing_summary.rpt)
- [Final routed resource utilization](implementation/final_routed_utilization.rpt)
- [Final hierarchical utilization](implementation/final_hierarchical_utilization.rpt)
- [Final clock summary](implementation/final_clock_summary.rpt)
- [Timing coverage report](implementation/final_timing_coverage.rpt)
- [Methodology report](implementation/final_methodology.rpt)
- [Routing status](implementation/fpga_top_route_status.rpt)
- [Default routed DRC](implementation/fpga_top_drc_routed.rpt)
- [Bitstream DRC](implementation/bitstream_drc.rpt)
- [Programming bitstream](bitstream/fpga_top.bit)
- [Bitstream checksum](bitstream/fpga_top.sha256)

## 15. Technical Limitations

Although the synthesis and implementation processes completed successfully, the following limitations remain.

### 15.1 Physical Hardware Verification

The generated bitstream has not yet been programmed onto the physical Nexys A7-100T FPGA.

Actual push-button operation, switch configuration, LED readback and board-level functionality must be verified during Phase 14.

### 15.2 Error Correction Capability

The Hamming(12,8) implementation is designed for single-bit error correction.

Reliable detection and correction of arbitrary multiple-bit errors are not guaranteed.

### 15.3 Image Resolution

The current implementation processes an 8 × 8 grayscale image.

Larger image resolutions would require increased storage capacity and modifications to the image addressing and control architecture.

### 15.4 Communication Channel

The BPSK communication channel is digitally modeled within the FPGA.

The implementation does not demonstrate transmission through a physical wireless channel or analog communication medium.

### 15.5 External Timing Constraints

The methodology report contains 30 warnings associated with missing external input and output delay constraints.

These warnings are documented as part of the standalone human-operated hardware interface design.

### 15.6 Asynchronous Inputs

Synchronization registers and button debouncing reduce risks associated with asynchronous inputs.

However, simulation and static timing analysis do not independently prove metastability-free physical operation.

The switches should be set to stable values before initiating a transmission.

### 15.7 Status Output Interpretation

The syndrome and error detection LEDs represent the final processed codeword rather than the error status of every individual reconstructed pixel.

The reserved LED 15 remains fixed at logic zero.

### 15.8 Reset Behavior

The reset operation resets the transmission controller and masks the reconstructed output display.

It does not erase every location in the reconstructed image RAM.

A start button held during reset release may initiate a transmission after the debounce interval. This particular operating condition has not been independently verified.

### 15.9 Maximum Operating Frequency

Timing closure was verified for the specified 100 MHz system clock.

The maximum achievable clock frequency has not been independently established.

### 15.10 Evidence Review

The archived screenshot filenames, file counts and non-zero file sizes were verified.

Independent visual inspection of all seven archived screenshots remains outstanding.

## 16. Conclusion and Hardware Testing Readiness

The integrated Hamming(12,8) error correction and BPSK-based image transmission system was successfully synthesized and implemented for the Nexys A7-100T FPGA.

The final implementation used 126 slice LUTs, 171 slice registers and 59 occupied slices, demonstrating low hardware resource utilization for the current image size.

All 291 routable nets were successfully routed without routing errors.

Post-route timing analysis confirmed positive setup, hold and pulse width slack values of 4.604 ns, 0.121 ns and 3.750 ns, respectively.

No analyzed internal timing endpoints remained unconstrained.

The default and bitstream-specific design rule checks reported zero violations.

The FPGA programming bitstream was successfully generated and archived. Its integrity was verified using SHA256 checksum comparison.

A total of 29 implementation evidence files were archived, and all 14 source-to-archive checksum comparisons passed.

The remaining methodology warnings and technical limitations have been documented.

The synthesis, implementation, timing verification, design rule verification and bitstream generation objectives have therefore been achieved.

The system is ready to proceed to Phase 14 — physical FPGA programming and hardware functionality verification.

Successful physical hardware operation must be confirmed before declaring the complete FPGA system fully validated.