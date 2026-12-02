# Hamming (7,4) Decoder Implementation
**Team Member:** SS  
**Module:** Digital System Design with HDL

## 1. Introduction

The Hamming (7,4) decoder is designed to receive a seven-bit encoded message and recover the original four-bit data.

It uses three parity-check bits to detect and identify a single-bit error in the received codeword. After identifying the incorrect bit, the decoder corrects it and extracts the original data.

## 2. Decoder Input and Output Signals

| Signal | Direction | Width | Description |
|---|---|---|---|
| received | Input | 7 bits | Received encoded data |
| syndrome | Output | 3 bits | Indicates the error position |
| error_detected | Output | 1 bit | Indicates a nonzero syndrome |
| corrected | Output | 7 bits | Corrected codeword |
| data_out | Output | 4 bits | Recovered original data |

## 3. Syndrome Calculation

The decoder calculates three syndrome bits using XOR operations.

S1 = R1 XOR R3 XOR R5 XOR R7

S2 = R2 XOR R3 XOR R6 XOR R7

S4 = R4 XOR R5 XOR R6 XOR R7

The syndrome is arranged as S4S2S1.

## 4. Error Detection

If the syndrome is 000, no error is detected.

If the syndrome is nonzero, it identifies an error position under the single-bit-error assumption.

## 5. Error Position Identification

The binary value of the syndrome represents the incorrect bit position.

For example:

S4S2S1 = 101

101 in binary equals 5 in decimal.

Therefore, position 5 is identified as incorrect.

## 6. Error Correction

The decoder flips the identified bit using the bitwise NOT operation.

The corrected codeword is then available at the corrected output.

## 7. Original Data Extraction

After correcting the received codeword, the decoder extracts data from positions 3, 5, 6 and 7.

These four bits represent the recovered original information.

## 8. Verilog Implementation

The decoder is implemented using:
- Continuous assignments for syndrome calculation.
- A comparison operation for error detection.
- An always @(*) block for error correction.
- Continuous assignments for original data extraction.

## 9. Testbench Design

A Verilog testbench was created to verify the decoder.

The planned tests include:
- All 16 possible four-bit data combinations.
- No-error condition.
- Single-bit errors at positions 1 through 7.

Total planned test cases: 128.

## 10. Limitations

The standard Hamming (7,4) decoder guarantees correction of a single-bit error. It cannot reliably correct double-bit errors.

## 11. Conclusion

The Hamming decoder performs syndrome calculation, single-bit error detection, error-position identification, error correction and recovery of the original four-bit data.