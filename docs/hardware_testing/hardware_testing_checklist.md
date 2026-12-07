# Physical FPGA Hardware Testing Checklist

## 1. Test Environment

- Project: FPGA Hamming Encoder Decoder and BPSK Image Transmission

- Target board: Digilent Nexys A7-100T

- FPGA device: xc7a100tcsg324-1

- Development tool: Vivado 2026.2

- Clock frequency: 100 MHz

- Image resolution: 8 × 8 grayscale

- Number of pixels: 64

- Bitstream: fpga_top.bit

- Implementation commit: e6aa908

- Test date:

- Tested by:

## 2. Board Setup and Programming

- [ ] Verify physical board model.

- [ ] Inspect board condition.

- [ ] Verify power source configuration.

- [ ] Connect USB programming cable.

- [ ] Open Vivado Hardware Manager.

- [ ] Detect the FPGA device.

- [ ] Verify bitstream checksum.

- [ ] Program the FPGA successfully.

- [ ] Capture programming evidence.

## 3. Reset Verification

- [ ] Press and release BTNU.

- [ ] Verify LED14 (Done) is OFF.

- [ ] Verify LED13 (Busy) is OFF.

- [ ] Verify LED12 (Error detected) is OFF.

- [ ] Verify LED0–LED11 are OFF.

- [ ] Verify LED15 remains OFF.

## 4. Normal Image Transmission

Configuration:

- SW10 = 0

- SW11 = 1

- SW9–SW6 = 0000

- Initial pixel address = 000000

Verification:

- [ ] Press BTNC to start.

- [ ] Verify LED14 turns ON.

- [ ] Verify LED13 is OFF after completion.

- [ ] Verify syndrome is 0.

- [ ] Verify LED12 is OFF.

- [ ] Verify pixel 0 equals hexadecimal 42.

- [ ] Verify all 64 reconstructed pixels.

- [ ] Capture photographic or video evidence.

## 5. Corrupted Image Transmission

Configuration:

- SW10 = 1

- SW11 = 0

- SW9–SW6 = 0110

- Initial pixel address = 000000

Verification:

- [ ] Press BTNC to start.

- [ ] Verify LED14 turns ON.

- [ ] Verify LED13 is OFF after completion.

- [ ] Verify syndrome is 6.

- [ ] Verify LED12 is ON.

- [ ] Verify pixel 0 equals hexadecimal 62.

- [ ] Verify all 64 corrupted pixel values.

- [ ] Capture photographic or video evidence.

## 6. Corrected Image Transmission

Configuration:

- SW10 = 1

- SW11 = 1

- SW9–SW6 = 0110

- Initial pixel address = 000000

Verification:

- [ ] Press BTNC to start.

- [ ] Verify LED14 turns ON.

- [ ] Verify LED13 is OFF after completion.

- [ ] Verify syndrome is 6.

- [ ] Verify LED12 is ON.

- [ ] Verify pixel 0 equals hexadecimal 42.

- [ ] Verify all 64 corrected pixel values.

- [ ] Capture photographic or video evidence.

## 7. Advanced Hardware Verification

- [ ] Verify repeated transmission.

- [ ] Verify held start button does not continuously restart transmission.

- [ ] Verify pixel address selection after transmission.

- [ ] Verify changing the read address does not require retransmission.

- [ ] Verify reset after completed transmission.

- [ ] Verify restart after reset.

- [ ] Verify invalid error position 0.

- [ ] Verify invalid error position 13.

- [ ] Verify invalid error position 14.

- [ ] Verify invalid error position 15.

- [ ] Verify reserved LED15 remains OFF.

## 8. Pixel Measurement Summary

| Mode | Expected measurements | Tested | Passed | Failed |
|---|---:|---:|---:|---:|
| Normal | 64 | | | |
| Corrupted | 64 | | | |
| Corrected | 64 | | | |
| Total | 192 | | | |

## 9. Evidence Collection

- [ ] Physical FPGA board photograph.

- [ ] FPGA connection photograph.

- [ ] Vivado Hardware Manager screenshot.

- [ ] Successful programming screenshot.

- [ ] Normal transmission evidence.

- [ ] Corrupted transmission evidence.

- [ ] Corrected transmission evidence.

- [ ] Multiple pixel readback evidence.

- [ ] Completed pixel measurement CSV.

- [ ] Final video demonstration.

## 10. Observations and Limitations

- Syndrome LEDs represent the final received codeword.

- The busy LED may not be visibly illuminated because transmission is very fast.

- The system supports single-bit error correction.

- Reset masks the displayed output but does not erase all RAM contents.

- BPSK communication is implemented as an internal digital model.

- Tests requiring precise sub-millisecond button or switch timing are covered by behavioral simulation and are not claimed as physically verified through manual operation.

## 11. Final Hardware Test Result

Overall status: NOT TESTED

Observed issues:

Corrective actions:

Conclusion:



