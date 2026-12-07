# Nexys A7-100T FPGA Board Quick Reference

## 1. Hardware Configuration

- Board: Digilent Nexys A7-100T

- FPGA: xc7a100tcsg324-1

- Clock frequency: 100 MHz

- Image resolution: 8 × 8 grayscale

- Total pixels: 64

- Error correction: Hamming(12,8)

- Communication: Digital BPSK

- Programming file: fpga_top.bit

## 2. Push-Button Assignments

| Button | Function |
|---|---|
| BTNC | Start image transmission |
| BTNU | Reset system |

## 3. Switch Assignments

| Switch | Function |
|---|---|
| SW0 | Pixel address bit 0 |
| SW1 | Pixel address bit 1 |
| SW2 | Pixel address bit 2 |
| SW3 | Pixel address bit 3 |
| SW4 | Pixel address bit 4 |
| SW5 | Pixel address bit 5 |
| SW6 | Error position bit 0 |
| SW7 | Error position bit 1 |
| SW8 | Error position bit 2 |
| SW9 | Error position bit 3 |
| SW10 | Error injection enable |
| SW11 | Error correction enable |
| SW12–SW15 | Unused |

## 4. LED Assignments

| LED | Function |
|---|---|
| LD0–LD7 | Reconstructed 8-bit pixel |
| LD8 | Syndrome bit 0 |
| LD9 | Syndrome bit 1 |
| LD10 | Syndrome bit 2 |
| LD11 | Syndrome bit 3 |
| LD12 | Error detected |
| LD13 | System busy |
| LD14 | Transmission completed |
| LD15 | Reserved, always OFF |

## 5. Operating Modes

| Parameter | Normal | Corrupted | Corrected |
|---|---|---|---|
| SW10 | OFF | ON | ON |
| SW11 | ON | OFF | ON |
| SW9–SW6 | 0000 | 0110 | 0110 |
| Error position | 0 | 6 | 6 |
| Initial address | 0 | 0 | 0 |

### Normal Transmission

Switches ON: SW11 only.

All other switches OFF for pixel address 0.

Expected complete LED value: 0x4042.

### Corrupted Transmission

Switches ON: SW7, SW8 and SW10.

All other switches OFF for pixel address 0.

Expected complete LED value: 0x5662.

### Corrected Transmission

Switches ON: SW7, SW8, SW10 and SW11.

All other switches OFF for pixel address 0.

Expected complete LED value: 0x5642.

## 6. Expected Results for Pixel Address 0

| Parameter | Normal | Corrupted | Corrected |
|---|---|---|---|
| Pixel decimal | 66 | 98 | 66 |
| Pixel hexadecimal | 42 | 62 | 42 |
| Pixel binary | 01000010 | 01100010 | 01000010 |
| Syndrome | 0 | 6 | 6 |
| Error detected | 0 | 1 | 1 |
| Busy after completion | 0 | 0 | 0 |
| Done | 1 | 1 | 1 |
| Reserved LED | 0 | 0 | 0 |

## 7. Pixel Address Selection

SW5–SW0 represent a six-bit binary address.

| Address | SW5–SW0 |
|---|---|
| 0 | 000000 |
| 1 | 000001 |
| 2 | 000010 |
| 3 | 000011 |
| 7 | 000111 |
| 8 | 001000 |
| 15 | 001111 |
| 16 | 010000 |
| 31 | 011111 |
| 32 | 100000 |
| 63 | 111111 |

After transmission completes, changing the address switches displays another reconstructed pixel stored in RAM. Retransmission is not required.

## 8. Error Position Selection

| Error position | SW9–SW6 |
|---|---|
| 0 | 0000 |
| 1 | 0001 |
| 2 | 0010 |
| 3 | 0011 |
| 4 | 0100 |
| 5 | 0101 |
| 6 | 0110 |
| 7 | 0111 |
| 8 | 1000 |
| 9 | 1001 |
| 10 | 1010 |
| 11 | 1011 |
| 12 | 1100 |
| 13 | 1101 |
| 14 | 1110 |
| 15 | 1111 |

Positions 1–12 are valid Hamming codeword error positions.

Positions 0, 13, 14 and 15 do not inject an error.

## 9. LED Binary-to-Decimal Conversion

| LED | Decimal weight |
|---|---:|
| LD0 | 1 |
| LD1 | 2 |
| LD2 | 4 |
| LD3 | 8 |
| LD4 | 16 |
| LD5 | 32 |
| LD6 | 64 |
| LD7 | 128 |

Add the weights of the illuminated pixel LEDs to calculate the reconstructed pixel value.

Example:

LD6 and LD1 ON:

64 + 2 = 66 = 0x42.

LD6, LD5 and LD1 ON:

64 + 32 + 2 = 98 = 0x62.

## 10. Standard Operating Procedure

1. Program the FPGA using the verified bitstream.

2. Press and release BTNU to reset the system.

3. Set the required error injection and correction switches.

4. Select pixel address 0.

5. Allow the switches to settle.

6. Press and release BTNC.

7. Verify LD14 is ON.

8. Observe the reconstructed pixel LEDs.

9. Verify the syndrome and error detection LEDs.

10. Change the pixel address switches to inspect additional pixels.

11. Record actual measurements in hardware_pixel_test_results.csv.

12. Repeat for the remaining operating modes.

## 11. Important Operating Notes

- Set the error configuration switches before pressing START.

- Release START before initiating another transmission.

- The entire 64-pixel image is processed during each transmission.

- The address switches select the displayed reconstructed pixel, not the transmitted pixel.

- Error configuration is captured when transmission starts.

- The busy LED may be too fast to observe manually.

- Syndrome and error detection LEDs represent the final received codeword.

- Error detection remains asserted when an injected error has been successfully corrected.

- Reset masks the output LEDs but does not erase the entire reconstructed image RAM.

- All values in this document are expected results until verified on physical hardware.

## 12. Related Reference Files

- expected_pixel_results.csv

- hardware_pixel_test_results.csv

- hardware_testing_checklist.md



