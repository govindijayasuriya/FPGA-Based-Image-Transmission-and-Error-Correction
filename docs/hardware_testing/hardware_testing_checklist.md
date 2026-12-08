# Physical FPGA Hardware Testing Checklist

## 1. Test Environment

- Project: FPGA Hamming Encoder Decoder and BPSK Image Transmission
- Target board: Digilent Nexys A7-100T
- FPGA device: xc7a100tcsg324-1
- Development tool: Vivado 2026.2
- Clock frequency: 100 MHz
- Image resolution: 8 x 8 grayscale
- Number of pixels: 64
- Bitstream: fpga_top.bit
- Implementation commit: e6aa908
- Test date: December 8, 2026
- Tested by: GS (Govindi Shashmini)

## 2. Board Setup and Programming

- [x] Verify physical board model.
- [x] Inspect visible board condition.
- [ ] Independently verify power source configuration.
- [x] Connect USB programming cable.
- [x] Open Vivado Hardware Manager (reported).
- [ ] Independently verify detected FPGA device details.
- [x] Verify archived bitstream checksum.
- [x] Obtain functional output from the programmed FPGA.
- [x] Save programming evidence.

Programming evidence:
[screenshot](screenshots/fpga_programming_success.png)

The programming screenshot has been archived but its
contents have not been independently reviewed.

The archived bitstream checksum was verified before
hardware testing. The exact programmed bitstream has
not been independently confirmed from the screenshot.

## 3. Reset Verification

- [x] Press and release BTNU.
- [x] Verify LED14 (Done) is OFF.
- [x] Verify LED13 (Busy) is OFF.
- [x] Verify LED12 (Error detected) is OFF.
- [x] Verify LED0-LED11 are OFF.
- [x] Verify LED15 remains OFF.

Expected LED output: 0x0000
Observed LED output: 0x0000

Result: PASS

Evidence:
[Reset verification](photos/reset_verification.jpg)

## 4. Normal Image Transmission

Configuration:

- SW10 = 0
- SW11 = 1
- SW9-SW6 = 0000
- Initial pixel address = 000000

Verification:

- [x] Press BTNC to start.
- [x] Verify LED14 turns ON.
- [x] Verify LED13 is OFF after completion.
- [x] Verify syndrome is 0.
- [x] Verify LED12 is OFF.
- [x] Verify pixel 0 equals hexadecimal 42.
- [ ] Verify all 64 reconstructed pixels.
- [x] Capture photographic or video evidence.

Expected pixel: 0x42 (66)
Observed pixel: 0x42 (66)
Expected LED output: 0x4042
Observed LED output: 0x4042

Physical coverage: 1 of 64 pixels (1.56%).

Result: PASS for the selected pixel.

Evidence:
[Normal transmission](photos/normal_transmission_address_00.jpg)

## 5. Corrupted Image Transmission

Configuration:

- SW10 = 1
- SW11 = 0
- SW9-SW6 = 0110
- Initial pixel address = 000000

Verification:

- [x] Press BTNC to start.
- [x] Verify LED14 turns ON.
- [x] Verify LED13 is OFF after completion.
- [x] Verify syndrome is 6.
- [x] Verify LED12 is ON.
- [x] Verify pixel 0 equals hexadecimal 62.
- [ ] Verify all 64 corrupted pixel values.
- [x] Capture photographic or video evidence.

Original pixel: 0x42 (66)
Expected corrupted pixel: 0x62 (98)
Observed corrupted pixel: 0x62 (98)
Expected LED output: 0x5662
Observed LED output: 0x5662

Physical coverage in the primary pixel CSV:
1 of 64 pixels (1.56%).

Result: PASS for the selected pixel.

Evidence:
[Corrupted transmission](photos/corrupted_transmission_address_00.jpg)

## 6. Corrected Image Transmission

Configuration:

- SW10 = 1
- SW11 = 1
- SW9-SW6 = 0110
- Initial pixel address = 000000

Verification:

- [x] Press BTNC to start.
- [x] Verify LED14 turns ON.
- [x] Verify LED13 is OFF after completion.
- [x] Verify syndrome is 6.
- [x] Verify LED12 is ON.
- [x] Verify pixel 0 equals hexadecimal 42.
- [ ] Verify all 64 corrected pixel values.
- [x] Capture photographic or video evidence.

Expected corrected pixel: 0x42 (66)
Observed corrected pixel: 0x42 (66)
Expected LED output: 0x5642
Observed LED output: 0x5642

### Selected Corrected Pixel Results

| Address | Expected Hex | Observed Hex | Decimal | Result |
|---:|---|---|---:|---|
| 0 | 42 | 42 | 66 | PASS |
| 1 | A9 | A9 | 169 | PASS |
| 2 | DA | DA | 218 | PASS |
| 7 | 5B | 5B | 91 | PASS |
| 16 | AB | AB | 171 | PASS |
| 32 | 90 | 90 | 144 | PASS |
| 63 | 85 | 85 | 133 | PASS |

Physical coverage: 7 of 64 pixels (10.94%).

Selected corrected pixel recovery: 100%.

Result: PASS for all seven selected pixels.

Evidence:

- [Address 00](photos/corrected_transmission_address_00.jpg)
- [Address 01](photos/corrected_pixel_address_01.webp)
- [Address 02](photos/corrected_pixel_address_02.webp)
- [Address 07](photos/corrected_pixel_address_07.jpg)
- [Address 16](photos/corrected_pixel_address_16.jpg)
- [Address 32](photos/corrected_pixel_address_32.jpg)
- [Address 63](photos/corrected_pixel_address_63.jpg)

## 7. Advanced Hardware Verification

- [x] Verify repeated transmission (passed on retry).
- [ ] Verify held start button does not continuously restart transmission.
- [x] Verify pixel address selection after transmission.
- [x] Verify changing the read address does not require retransmission.
- [x] Verify reset after completed transmission.
- [x] Verify restart after reset.
- [ ] Fully verify invalid error position 0 (OUTPUT MATCH).
- [ ] Fully verify invalid error position 13 (OUTPUT MATCH).
- [ ] Fully verify invalid error position 14 (OUTPUT MATCH).
- [ ] Fully verify invalid error position 15 (OUTPUT MATCH).
- [x] Verify reserved LED15 remains OFF in observed outputs.
- [x] Verify final corrected transmission.
- [ ] Physically verify start while busy.
- [ ] Physically verify reset during transmission.
- [ ] Physically verify configuration stability during transmission.
- [ ] Physically verify button bounce rejection.

### Control Test Summary

| Result | Count |
|---|---:|
| PASS | 6 |
| FAIL | 1 |
| OUTPUT MATCH | 4 |
| NOT TESTED | 5 |
| Total | 16 |

The initial repeated-transmission attempt failed.
The subsequent retry produced the expected output.

Invalid error positions produced the expected
displayed output. Individual transmission sequences
were not independently confirmed.

Detailed results:
[Control test results](hardware_control_test_results.csv)

## 8. Pixel Measurement Summary

| Mode | Expected measurements | Tested | Passed | Failed | Not tested |
|---|---:|---:|---:|---:|---:|
| Normal | 64 | 1 | 1 | 0 | 63 |
| Corrupted | 64 | 1 | 1 | 0 | 63 |
| Corrected | 64 | 7 | 7 | 0 | 57 |
| Total | 192 | 9 | 9 | 0 | 183 |

- Recorded pixel test pass rate: 100%.
- Overall recorded physical pixel coverage: 4.69%.
- Corrected-mode physical coverage: 10.94%.

The additional corrupted address 63 observation
is recorded separately in the control test CSV.

These statistics describe the primary pixel test
CSV and do not represent exhaustive hardware testing.

Detailed results:
[Pixel test results](hardware_pixel_test_results.csv)

## 9. Evidence Collection

- [x] Physical FPGA board photograph.
- [x] FPGA connection visible in hardware photographs.
- [x] Vivado programming screenshot saved.
- [ ] Independently review successful programming screenshot.
- [x] Normal transmission evidence.
- [x] Corrupted transmission evidence.
- [x] Corrected transmission evidence.
- [x] Multiple pixel readback evidence.
- [x] Pixel measurement CSV updated for selected tests.
- [x] Hardware control test results CSV.
- [x] Hardware testing limitations document.
- [x] Record hardware demonstration video.
- [ ] Complete video editing.
- [ ] Archive final edited demonstration video.

Evidence inventory:

- Hardware photographs: 17.
- Vivado programming screenshots: 1.
- Demonstration video: recorded, archiving pending.

## 10. Observations and Limitations

- Syndrome LEDs represent the final received codeword.
- The busy LED may not be visibly illuminated because transmission is very fast.
- The system supports single-bit error correction.
- Reset masks the displayed output but does not clear all RAM contents.
- BPSK communication is implemented as an internal digital model.
- Timing-sensitive control tests are covered by behavioral simulation.
- Exhaustive physical image readback was not performed.
- Full-image physical MAE, MSE, RMSE and PSNR were not measured.
- The initial repeated-transmission failure remains unexplained.
- Invalid error position results are classified as OUTPUT MATCH.
- Programming screenshot contents require independent review.
- Final video editing and archiving remain pending.

Further details:
[Hardware testing limitations](hardware_testing_limitations.md)

## 11. Final Hardware Test Result

Overall status: PASS - Selected functional hardware
verification, with documented limitations.

### Observed Issues

The initial repeated-transmission attempt displayed
0x0000 instead of the expected 0x56A5.

### Corrective Actions

The transmission was retried using the intended
switch configuration and start button.

The retry produced the expected output of 0x56A5.

No RTL modification was performed.
The root cause remains unconfirmed.

### Conclusion

The physical FPGA produced the expected normal,
corrupted and corrected transmission outputs
for the selected pixel measurements.

All nine recorded primary pixel test cases passed.

All seven selected corrected pixels matched their
original grayscale pixel values.

The physical results are consistent with the
complete simulation-based image analysis.

The selected functional hardware verification
supports the operation of the FPGA-based Hamming
error correction and BPSK image transmission system.

Exhaustive physical verification and final video
archiving remain outside the completed test scope.
