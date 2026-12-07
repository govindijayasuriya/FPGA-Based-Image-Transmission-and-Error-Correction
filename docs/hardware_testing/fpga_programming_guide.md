# FPGA Programming and Lab Demonstration Guide

## 1. Target Hardware

- Board: Digilent Nexys A7-100T

- Device: xc7a100tcsg324-1

- Clock frequency: 100 MHz

- Software: Vivado 2026.2

- Design top module: fpga_top

- Implementation commit: e6aa908

## 2. Required Equipment

- Nexys A7-100T FPGA board

- Laptop with Vivado installed

- Compatible USB data/programming cable

- Laptop charger

- Backup storage device

- Camera or mobile phone for recording

## 3. Verified Bitstream

Bitstream location:

E:/Projects/FPGA-Hamming-Encoder-Decoder/docs/fpga_implementation/bitstream/fpga_top.bit

File size: 3825909 bytes

SHA256:

5BF5D2004BC19118041430AC80B8A83F0AE087D96EB93A8FEBD503227B7EFC69

## 4. Physical Board Inspection

1. Confirm the board is a Nexys A7-100T.

2. Inspect the board for visible damage.

3. Identify the USB programming port.

4. Verify the power source configuration.

5. Keep the board switched off during initial inspection.

6. Confirm the correct power configuration using the

&#x20;  board reference manual or laboratory supervisor.

## 5. Connect the FPGA Board

1. Connect the USB data cable to the programming port.

2. Connect the other end to the laptop.

3. Switch on the FPGA board.

4. Verify the board power indicator.

5. Confirm that the computer detects the USB interface.

## 6. Open Vivado Hardware Manager

1. Launch Vivado.

2. Select Open Hardware Manager.

3. Select Open Target.

4. Select Auto Connect.

5. Wait for hardware detection.

6. Confirm that the detected FPGA is an XC7A100T.

Do not program an incompatible FPGA device.

## 7. Program the FPGA

1. Right-click the detected FPGA device.

2. Select Program Device.

3. Browse to the verified fpga_top.bit file.

4. Leave the debug probes file empty if requested.

5. Select Program.

6. Wait for programming to complete.

7. Confirm successful programming.

8. Capture a Hardware Manager screenshot.

## 8. Reset Verification

1. Release the START button if it is pressed.

2. Press and release BTNU.

3. Allow the reset release delay to complete.

4. Verify LD0-LD15 are OFF.

## 9. Normal Transmission

1. Set all switches OFF except SW11.

2. Press and release BTNC.

3. Verify LD14 is ON.

4. Verify LD12 is OFF.

5. Verify LD6 and LD1 are ON.

6. Expected pixel: 0x42.

7. Expected complete LED value: 0x4042.

8. Record actual results.

## 10. Corrupted Transmission

1. Set SW7, SW8 and SW10 ON.

2. Set all other switches OFF.

3. Press and release BTNC.

4. Verify LD14 is ON.

5. Verify LD12 is ON.

6. Verify syndrome equals 6.

7. Expected pixel: 0x62.

8. Expected complete LED value: 0x5662.

9. Record actual results.

## 11. Corrected Transmission

1. Set SW7, SW8, SW10 and SW11 ON.

2. Set all other switches OFF.

3. Press and release BTNC.

4. Verify LD14 is ON.

5. Verify LD12 is ON.

6. Verify syndrome equals 6.

7. Expected pixel: 0x42.

8. Expected complete LED value: 0x5642.

9. Record actual results.

## 12. Full Image Readback

1. Complete transmission in the selected mode.

2. Change SW5-SW0 to select pixel addresses 0-63.

3. Observe LD7-LD0 for each address.

4. Compare against expected_pixel_results.csv.

5. Record actual values in hardware_pixel_test_results.csv.

6. Repeat for all three operating modes.

Total planned pixel measurements: 192.

## 13. Troubleshooting

If the FPGA is not detected:

- Verify board power.

- Verify the USB programming port.

- Verify the cable supports data transfer.

- Try another USB port.

- Check Vivado cable drivers.

- Close and reopen the hardware target.

If programming fails:

- Verify the detected FPGA model.

- Verify the bitstream file path.

- Verify the bitstream checksum.

- Check the USB connection.

If LED outputs are incorrect:

- Reset the system.

- Verify switch positions.

- Verify the selected pixel address.

- Release START before pressing it again.

- Verify that LD14 indicates completion.

- Compare the actual LED values with the reference table.

Do not modify RTL or regenerate the bitstream before

identifying the cause of the problem.

## 14. Evidence Collection

Capture the following:

- Physical FPGA board

- USB connection

- Detected FPGA device

- Successful programming

- Reset verification

- Normal transmission

- Corrupted transmission

- Corrected transmission

- Multiple pixel readback

- Completed hardware measurement records

## 15. Shutdown Procedure

1. Save all hardware measurement records.

2. Save screenshots and video recordings.

3. Close the Vivado hardware target.

4. Switch off the FPGA board.

5. Disconnect the USB cable.

6. Return the laboratory equipment safely.

The FPGA configuration is volatile and must normally

be programmed again after power cycling.

## 16. Verification Status

Bitstream generation: COMPLETED

Bitstream checksum verification: COMPLETED

Physical board inspection: PENDING

Physical FPGA programming: NOT TESTED

Physical hardware verification: NOT TESTED

Video demonstration: PENDING


