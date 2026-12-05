\# Hamming(12,8) Encoder and Decoder



\## 1. Overview



The Hamming(12,8) code accepts 8 data bits and produces a 12-bit codeword containing 8 data bits and 4 parity bits.



The design uses even parity and supports detection and correction of single-bit errors.



\## 2. Bit Mapping



| Codeword position | Signal | Verilog index |

|---|---|---|

| 1 | P1 | codeword\[11] |

| 2 | P2 | codeword\[10] |

| 3 | D1 | codeword\[9] |

| 4 | P4 | codeword\[8] |

| 5 | D2 | codeword\[7] |

| 6 | D3 | codeword\[6] |

| 7 | D4 | codeword\[5] |

| 8 | P8 | codeword\[4] |

| 9 | D5 | codeword\[3] |

| 10 | D6 | codeword\[2] |

| 11 | D7 | codeword\[1] |

| 12 | D8 | codeword\[0] |



Data mapping: D1 = data\_in\[7] through D8 = data\_in\[0].



\## 3. Parity Equations



The four even-parity bits are calculated as follows:



\- P1 = D1 XOR D2 XOR D4 XOR D5 XOR D7

\- P2 = D1 XOR D3 XOR D4 XOR D6 XOR D7

\- P4 = D2 XOR D3 XOR D4 XOR D8

\- P8 = D5 XOR D6 XOR D7 XOR D8



\## 4. Encoder Interface



```verilog

module hamming\_encoder (

&#x20;   input  wire \[7:0]  data\_in,

&#x20;   output wire \[11:0] codeword

);

```



The encoder calculates the four parity bits and combines them with the eight data bits to produce a 12-bit codeword.



\## 5. Decoder Interface



```verilog

module hamming\_decoder (

&#x20;   input  wire \[11:0] codeword\_in,

&#x20;   output wire \[7:0]  data\_out,

&#x20;   output wire \[3:0]  syndrome,

&#x20;   output wire        error\_detected

);

```



The decoder calculates the syndrome using the received codeword.



\- Syndrome 0: no error detected.

\- Syndrome 1–12: identifies a valid single-bit error position for correction.

\- Syndrome 13–15: invalid positions; no bit correction is performed.



The corrected data bits are then extracted to produce the 8-bit output.



\## 6. Testbench Coverage



\### Encoder



The encoder testbench checks all 256 possible 8-bit input values against independently calculated expected codewords.



\### Decoder



The decoder testbench checks 256 possible data values under 13 conditions each:



\- No error.

\- One error at each of the 12 codeword positions.



Total expected decoder test cases: 256 × 13 = 3,328.



\## 7. Simulation Status



Simulation results are pending. The testbenches have been prepared for execution in Vivado. Actual pass/fail results should be recorded after simulation.



