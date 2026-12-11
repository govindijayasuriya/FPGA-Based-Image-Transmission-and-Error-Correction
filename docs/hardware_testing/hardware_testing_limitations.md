# Hardware Testing Limitations

## 1. Physical Pixel Test Coverage

The original image contains 64 grayscale pixels.

Physical hardware verification was performed using selected
pixel addresses rather than exhaustive image readback.

- Normal mode: 1 of 64 pixels tested.
- Corrupted mode: 1 of 64 pixels tested.
- Corrected mode: 7 of 64 pixels tested.
- Total recorded pixel test cases: 192.
- Physically tested cases: 9.
- Passed pixel cases: 9.
- Failed pixel cases: 0.
- Untested pixel cases: 183.
- Tested pixel pass rate: 100%.
- Overall physical pixel test coverage: 4.69%.

The corrected-mode physical test coverage was 10.94%.

The 100% tested pass rate must not be interpreted as
complete physical image recovery accuracy.

## 2. Simulation and Hardware Verification

All 64 pixels were evaluated in each transmission mode
during simulation-based image analysis.

The physical FPGA results were consistent with the
expected simulation results for the selected pixels.

Full-image physical verification was not performed.

## 3. Image Quality Metrics

MAE, MSE, RMSE and PSNR were calculated using the complete
simulation-generated reconstructed images.

These metrics were not calculated for the complete
physical FPGA reconstructed image because exhaustive
hardware pixel readback was not performed.

## 4. Manual LED Readback

Physical pixel values were verified by observing the
eight pixel output LEDs on the Nexys A7 board.

Photographs were collected as supporting evidence.

Manual visual verification is subject to observation
and interpretation limitations.

The syndrome and error detection LEDs represent the
final received codeword rather than the selected
readback pixel.

## 5. Repeated Transmission Observation

The initial repeated-transmission attempt displayed
a full LED output of 0x0000 instead of 0x56A5.

A subsequent retry produced the expected output of
0x56A5.

The exact cause of the initial unexpected output
was not established.

The initial failure and successful retry were both
recorded in the hardware control test results.

## 6. Invalid Error Position Verification

Invalid error positions 0, 13, 14 and 15 produced
the expected displayed LED output of 0x4085.

These results are classified as OUTPUT MATCH because
individual transmission sequences were not
independently confirmed through continuous observation.

## 7. Timing-Sensitive Hardware Tests

The following tests were verified in behavioral
simulation but were not independently verified
on the physical FPGA:

- Start while busy.
- Reset during transmission.
- Held start single-pulse behavior.
- Configuration stability during transmission.
- Button bounce rejection.

The image transmission operation takes approximately
36 microseconds according to the design and simulation.

This short duration makes manual observation of
transient control signals difficult.

## 8. Reset Verification

The reset test confirmed that the user output LEDs
returned to the expected cleared state while the
FPGA remained configured.

This observation does not establish that internal
image RAM contents were physically cleared.

Restart after reset produced the expected output.

## 9. Communication Channel

The implemented BPSK communication system operates
as an internal digital communication model.

An external analog or wireless RF communication
channel was not implemented or physically evaluated.

## 10. Error Correction Capability

The Hamming(12,8) implementation is designed for
single-bit error correction.

Reliable correction of multiple simultaneous bit
errors is outside the verified system capability.

## 11. Hardware Evidence

Seventeen hardware photographs and one Vivado
programming screenshot were saved.

The programming screenshot contents have not yet
been independently reviewed.

The initial unsuccessful repeated-transmission
photograph is not currently archived in the
repository evidence folder.

A hardware demonstration video was recorded.

Video editing and final video archiving remain pending.

## 12. Conclusion

The selected physical hardware results support the
functional operation of the implemented FPGA-based
Hamming error correction and BPSK image transmission
system.

The results should be interpreted within the scope
of the completed physical tests and the documented
verification limitations.
