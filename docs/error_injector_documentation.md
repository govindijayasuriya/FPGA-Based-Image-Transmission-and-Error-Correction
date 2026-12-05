# Error Injector, BPSK Channel and System Testing
**Team Member:** AH  
**Module:** EC5202 Digital System Design with HDL

This document has two parts:

- **Part A** – the original Hamming (7,4) bit error injector (phase 1, already merged into `main`).
- **Part B** – the BPSK communication channel and symbol error injector for the image transmission system (phase 2, branch `feature/bpsk-channel`).

---

# Part A – Hamming (7,4) Bit Error Injector (Phase 1)

## A1. Introduction

The error injector acts as a "noisy channel" between the encoder and the decoder. Instead of waiting for a real transmission error, it deliberately flips one selected bit of the 7-bit codeword so we can show that the decoder detects and corrects it.

## A2. Input and Output Signals

| Signal | Direction | Width | Description |
|---|---|---|---|
| codeword | Input | 7 bits | Codeword from the encoder |
| error_pos | Input | 3 bits | Bit position to flip (1-7), 0 = no error |
| error_enable | Input | 1 bit | 1 = inject error, 0 = pass codeword unchanged |
| received | Output | 7 bits | Codeword after error injection |

On the board: SW4-SW6 = error_pos, SW7 = error_enable.

## A3. How It Works

1. An `error_mask` is built with a single 1 at the selected position (position 1 = bit 0, ..., position 7 = bit 6).
2. If `error_enable` is 0, or `error_pos` is 0, the mask is all zeros.
3. The output is `received = codeword ^ error_mask`.

XOR with 1 inverts a bit, XOR with 0 leaves it unchanged, so exactly one bit (or none) is changed.

## A4. Results

- Error injector testbench: 4 codewords x 2 enable states x 8 positions = **64 cases passed**.
- Full system testbench (`tb_top.v`, with GS): 16 data inputs x 8 positions x 2 enable states = **256 cases passed**.

The phase 1 source is kept in the git history (commit `809a27d`, merged into `main`).

---

# Part B – BPSK Channel and Symbol Error Injector (Phase 2)

## B1. Where my part fits

```text
Image ROM -> Hamming(12,8) Encoder -> [ BPSK TRANSCEIVER ] -> Hamming(12,8) Decoder -> Image RAM
                                        |
                                        +-- bpsk_modulator   (serialize + carrier)
                                        +-- bpsk_channel     (wire + error_injector)
                                        +-- bpsk_demodulator (correlate + rebuild codeword)
```

The FSM controller (GS) starts the transceiver with `tx_start` and waits for `rx_valid`.

## B2. Files

| File | Purpose |
|---|---|
| rtl/bpsk_modulator.v | Sends the 12-bit codeword MSB first, 4 carrier samples per bit |
| rtl/error_injector.v | Inverts all samples of one selected symbol (modified from phase 1) |
| rtl/bpsk_channel.v | Internal FPGA wire channel containing the error injector |
| rtl/bpsk_demodulator.v | Correlates with the reference carrier and rebuilds the codeword |
| rtl/bpsk_transceiver.v | Connects the three blocks and implements the handshake |
| simulation/tb_error_injector.v | Exhaustive test of the symbol error injector |
| simulation/tb_bpsk.v | Complete transceiver test |

## B3. What is BPSK?

BPSK (Binary Phase Shift Keying) sends each bit by changing the **phase** of a carrier wave:

- bit 1 -> carrier sent normally (0 degrees)
- bit 0 -> carrier inverted (180 degrees)

We do not have an analog carrier inside the FPGA, so the carrier is represented by **4 signed digital samples per symbol** (2-bit signed values, -1 / 0 / +1):

| Sample number | 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| Reference carrier | +1 | 0 | -1 | 0 |
| Bit 1 | +1 | 0 | -1 | 0 |
| Bit 0 | -1 | 0 | +1 | 0 |

These 4 values are one cycle of a sampled cosine wave (cos 0, cos 90, cos 180, cos 270).

One codeword = 12 symbols x 4 samples = **48 samples**, one sample per clock.

## B4. Modulator (`bpsk_modulator.v`)

1. When `load` is high, the codeword is copied into a 12-bit shift register.
2. A 2-bit `phase` counter counts the samples inside a symbol (0-3).
3. A `symbol` counter counts the symbols (1-12). It is also sent to the error injector as `symbol_pos`.
4. The bit being sent is always `shift_reg[11]`, so the **MSB is sent first**. After 4 samples the register shifts left by one.
5. A small case statement gives the carrier sample for the current phase. If the bit is 0 the sample is negated.

## B5. Symbol Error Injector (`error_injector.v`)

| Signal | Direction | Width | Description |
|---|---|---|---|
| sample_in | Input | 2 bits signed | Carrier sample from the modulator |
| symbol_pos | Input | 4 bits | Symbol currently being sent (1-12) |
| error_enable | Input | 1 bit | 1 = inject error |
| error_pos | Input | 4 bits | Symbol to corrupt (1-12), 0 = no error |
| sample_out | Output | 2 bits signed | Sample after the channel |

```verilog
valid_pos  = (error_pos >= 1) && (error_pos <= 12);
flip       = error_enable && valid_pos && (symbol_pos == error_pos);
sample_out = flip ? -sample_in : sample_in;
```

Because `symbol_pos` stays the same for all 4 samples of a symbol, **all four samples** of the selected symbol are inverted. Inverting the samples is a 180 degree phase shift, which is exactly what turns a 1 into a 0 (or a 0 into a 1). So one corrupted symbol = one wrong bit, which Hamming(12,8) can correct.

Positions 0 and 13-15 never cause an error (a 12-bit word has no position 13-15).

Phase 1 vs phase 2:

| | Phase 1 | Phase 2 |
|---|---|---|
| What is corrupted | one bit of a 7-bit codeword | one BPSK symbol (4 samples) of a 12-bit codeword |
| How | XOR with a one-hot mask | sign inversion of the samples |
| Positions | 1-7 (3-bit) | 1-12 (4-bit) |

## B6. Channel (`bpsk_channel.v`)

The transmitter and receiver are on the same FPGA, so the channel is a direct wire. The only "noise" is the controlled error from the error injector, which is placed inside the channel.

## B7. Coherent Demodulator (`bpsk_demodulator.v`)

The receiver uses the same reference carrier. For each symbol it multiplies every received sample by the matching reference sample and adds them (**correlation**):

```text
bit 1 : (+1)(+1) + (0)(0) + (-1)(-1) + (0)(0) = +2
bit 0 : (-1)(+1) + (0)(0) + (+1)(-1) + (0)(0) = -2
```

Multiplying by +1 is an add, by -1 is a subtract and by 0 is nothing, so no multiplier is needed. The sum is kept in a 4-bit signed register (the 2-bit sample is sign-extended first).

After the 4th sample: sum > 0 -> bit 1, otherwise bit 0. The bit is shifted into a 12-bit register from the right, so after 12 symbols the first (MSB) bit is back at bit 11 and the codeword is rebuilt. `codeword_done` pulses for one clock.

## B8. Transceiver and Handshake (`bpsk_transceiver.v`)

Two states: `IDLE` and `TRANSMIT`.

| Rule (module_interfaces.md, section 8) | How it is done |
|---|---|
| Accept start only when busy is low | `accept = start && (state == IDLE)` |
| Capture codeword_in, error_enable, error_pos at start | codeword loaded into the modulator, error settings stored in registers |
| busy high during transmission | `busy = (state == TRANSMIT)` |
| rx_valid one clock when complete | set when `codeword_done` arrives, cleared every other clock |
| codeword_out valid with rx_valid and stable until next transaction | stored in `codeword_out_reg` |
| Ignore start while busy | start is only checked in IDLE |
| Reset clears state, busy and rx_valid | synchronous active-high reset in all blocks |

Timing: start accepted -> 48 sample clocks -> 1 clock to finish -> `rx_valid` is high on the **50th clock** after start. At 100 MHz one codeword takes 500 ns, so 256 pixels take about 128 us of transmission time.

## B9. Testing

### Symbol error injector testbench (`tb_error_injector.v`)

Every combination of sample_in (-1, 0, +1), symbol_pos (0-15), error_enable (0, 1) and error_pos (0-15) = **1536 cases**. The expected value is worked out in the testbench and compared with the output.

### BPSK transceiver testbench (`tb_bpsk.v`)

| Test | What is checked | Checks |
|---|---|---|
| 1. Carrier samples | Codeword 011101001100 (pixel 172): all 48 samples follow the BPSK table, MSB first; with an error at position 6 only samples of symbol 6 are inverted | 147 |
| 2. Clean transmission | All 4096 possible 12-bit codewords received correctly | 4096 |
| 3. Single-symbol errors | All 4096 codewords x error positions 1-12: exactly the selected bit is flipped | 49152 |
| 4. Invalid / disabled | Positions 0, 13, 14, 15 and disabled injection cause no error | 256 |
| 5. Handshake | busy timing, rx_valid 1-clock pulse after 50 clocks, codeword_out stable, start while busy ignored, inputs captured at start, reset during transmission and recovery | 17 |

Total: **53,668 checks**.

Expected console example (Test 1):

```text
sent 011101001100, received 011101001100 (no error)
sent 011101001100, received 011100001100 (error at position 6)
```

The second word has bit 6 flipped. When the Hamming(12,8) decoder is connected, the syndrome will be 6 and it will correct this bit back.

### Results

Status: **pending** – the Vivado XSim run and evidence will be done by GS during integration.

How to run (both testbenches are longer than the default 1000 ns, so use `run all`):

- `tb_error_injector` (about 15 us) – expected: `RESULT: ALL 1536 ERROR INJECTOR CASES PASSED`
- `tb_bpsk` (about 27 ms) – expected: `Passed checks : 53668`, `Failed checks : 0`, `RESULT: ALL BPSK TESTS PASSED`

`tb_bpsk` writes `tb_bpsk.vcd` for Test 1 only (the first two transmissions: no error, then an error at position 6), so the waveform file stays small.

Evidence (console screenshots, waveform screenshot and `.wcfg`) should be saved in `docs/simulation_results/bpsk/`.

## B10. Limitations and integration notes

- The channel is an internal wire, so the only errors are the ones we inject. There is no random noise model.
- Only one symbol can be corrupted per codeword, because Hamming(12,8) can only correct one bit.
- Transmitter and receiver share the same clock and start at the same time, so carrier synchronization is assumed (no carrier/timing recovery).
- Simulation, synthesis and FPGA testing will be done after GS integrates the full system.
- The error injector interface changed from phase 1 (7-bit codeword) to phase 2 (signed samples), as agreed in `module_interfaces.md`. The old `hamming_top.v` / `tb_top.v` still use the phase 1 ports, so they must be updated during integration (GS).
