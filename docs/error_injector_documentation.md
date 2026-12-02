# Error Injector and System Testing
**Team Member:** AH  
**Module:** Digital System Design with HDL

## 1. Introduction

The error injector acts as a "noisy channel" between the encoder and the decoder. Instead of waiting for a real transmission error, it deliberately flips one selected bit of the 7-bit codeword so we can show that the decoder detects and corrects it.

## 2. Input and Output Signals

| Signal | Direction | Width | Description |
|---|---|---|---|
| codeword | Input | 7 bits | Codeword from the encoder |
| error_pos | Input | 3 bits | Bit position to flip (1-7), 0 = no error |
| error_enable | Input | 1 bit | 1 = inject error, 0 = pass codeword unchanged |
| received | Output | 7 bits | Codeword after error injection |

On the board: SW4-SW6 = error_pos, SW7 = error_enable.

## 3. How It Works

1. An `error_mask` is built with a single 1 at the selected position (position 1 = bit 0, ..., position 7 = bit 6).
2. If `error_enable` is 0, or `error_pos` is 0, the mask is all zeros.
3. The output is `received = codeword ^ error_mask`.

XOR with 1 inverts a bit, XOR with 0 leaves it unchanged, so exactly one bit (or none) is changed.

Example (data 1011, codeword written as codeword[6:0]):

| | Value |
|---|---|
| codeword | 1100110 |
| error_pos | 3 |
| error_mask | 0000100 |
| received | 1100010 |

Hamming positions start at 1 but Verilog bit indexes start at 0, so position *n* maps to `codeword[n-1]`.

## 4. Error Injector Testbench (tb_error_injector.v)

Tested 4 codewords (1100110, 0000000, 1111111, 0110011) with every combination of enable (0/1) and position (0-7).

- Enable = 0: output equals input for all positions
- Enable = 1, position 0: output equals input
- Enable = 1, positions 1-7: exactly the selected bit is flipped

**Result:** All 64 test cases passed.

## 5. Full System Testbench (tb_top.v)

Connects encoder -> error injector -> decoder and tests all 16 data inputs x 8 positions x 2 enable states = 256 cases. Each case checks:

- syndrome = error_pos when enabled, 000 when disabled
- corrected codeword = original encoder codeword
- data_out = data_in

**Result:** All 256 cases passed.

## 6. Limitation

Hamming (7,4) can only correct one wrong bit. That is why the injector flips at most one bit.
