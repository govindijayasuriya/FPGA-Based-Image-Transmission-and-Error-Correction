\# Common Module Interface Specifications



\## 1. General Design Rules



\- All sequential modules use the same 100 MHz system clock.

\- Reset is synchronous and active-high.

\- Hamming encoding and decoding use combinational logic.

\- Image ROM and RAM use synchronous reads.

\- Image RAM writes occur on the rising clock edge when write\_en is asserted.

\- Start and receive-valid signals are single-clock-cycle pulses.

\- All modules must follow the agreed port names and signal widths.



\## 2. Hamming Encoder — SS



File: rtl/hamming\_encoder.v



```verilog

module hamming\_encoder (

&#x20;   input  wire \[7:0]  data\_in,

&#x20;   output wire \[11:0] codeword

);

```



The encoder converts an eight-bit pixel into a twelve-bit Hamming codeword using even parity.



\## 3. Hamming Decoder — SS



File: rtl/hamming\_decoder.v



```verilog

module hamming\_decoder (

&#x20;   input  wire \[11:0] codeword\_in,

&#x20;   output wire \[7:0]  data\_out,

&#x20;   output wire \[3:0]  syndrome,

&#x20;   output wire        error\_detected

);

```



The decoder calculates the syndrome, corrects valid single-bit errors and extracts the original eight data bits.



A zero syndrome indicates no detected error.



Syndromes 1–12 identify valid correction positions.



Syndromes 13–15 must not cause an out-of-range bit correction.



\## 4. Hamming Bit Position Convention



| Position | Codeword Index | Function |

|---|---|---|

| 1 | codeword\[11] | P1 |

| 2 | codeword\[10] | P2 |

| 3 | codeword\[9] | D1 |

| 4 | codeword\[8] | P4 |

| 5 | codeword\[7] | D2 |

| 6 | codeword\[6] | D3 |

| 7 | codeword\[5] | D4 |

| 8 | codeword\[4] | P8 |

| 9 | codeword\[3] | D5 |

| 10 | codeword\[2] | D6 |

| 11 | codeword\[1] | D7 |

| 12 | codeword\[0] | D8 |



D1 corresponds to data\_in\[7].



D8 corresponds to data\_in\[0].



Parity equations:



```text

P1 = D1 XOR D2 XOR D4 XOR D5 XOR D7

P2 = D1 XOR D3 XOR D4 XOR D6 XOR D7

P4 = D2 XOR D3 XOR D4 XOR D8

P8 = D5 XOR D6 XOR D7 XOR D8

```



Example:



```text

Original pixel: 10101100

Decimal value: 172

Encoded word: 011101001100

```



\## 5. Image ROM — PJ



File: rtl/image\_rom.v



```verilog

module image\_rom (

&#x20;   input  wire       clk,

&#x20;   input  wire \[7:0] addr,

&#x20;   output reg  \[7:0] pixel

);

```



The ROM stores 256 eight-bit grayscale pixels.



The memory initialization file is images/memory/image.mem.



Pixel values are stored in row-major order, with one two-digit hexadecimal value per line.



The pixel output is updated on the rising clock edge.



\## 6. Image RAM — PJ



File: rtl/image\_ram.v



```verilog

module image\_ram (

&#x20;   input  wire       clk,

&#x20;   input  wire       write\_en,

&#x20;   input  wire \[7:0] write\_addr,

&#x20;   input  wire \[7:0] data\_in,

&#x20;   input  wire \[7:0] read\_addr,

&#x20;   output reg  \[7:0] data\_out

);

```



The RAM stores 256 recovered eight-bit pixels.



Writing and reading use the rising clock edge.



The read output returns the previously stored value during a simultaneous read and write to the same address.



The reconstructed image is read after transmission is complete.



\## 7. BPSK Transceiver — AH



File: rtl/bpsk\_transceiver.v



```verilog

module bpsk\_transceiver (

&#x20;   input  wire        clk,

&#x20;   input  wire        rst,

&#x20;   input  wire        start,

&#x20;   input  wire \[11:0] codeword\_in,

&#x20;   input  wire        error\_enable,

&#x20;   input  wire \[3:0]  error\_pos,

&#x20;   output wire        busy,

&#x20;   output wire        rx\_valid,

&#x20;   output wire \[11:0] codeword\_out

);

```



The transceiver integrates serialization, modulation, channel, error injection, demodulation and received codeword reconstruction.



The most significant codeword bit is transmitted first.



Each symbol contains four signed digital samples.



```text

Reference carrier: +1, 0, -1, 0



Binary 1: +1, 0, -1, 0

Binary 0: -1, 0, +1, 0

```



Carrier samples use signed two-bit values.



The demodulator correlates received samples with the reference carrier.



Each codeword contains 48 carrier samples.



\## 8. BPSK Handshake Rules



\- Accept start only when busy is low.

\- Capture codeword\_in, error\_enable and error\_pos when accepting start.

\- Assert busy while transmission is in progress.

\- Assert rx\_valid for one clock cycle when the received codeword is complete.

\- Make codeword\_out valid when rx\_valid is asserted.

\- Keep codeword\_out stable until the next transaction or reset.

\- Ignore new start requests while busy is high.

\- Reset clears the transaction state, busy and rx\_valid.



\## 9. Symbol Error Injector — AH



File: rtl/error\_injector.v



```verilog

module error\_injector (

&#x20;   input  wire signed \[1:0] sample\_in,

&#x20;   input  wire        \[3:0] symbol\_pos,

&#x20;   input  wire              error\_enable,

&#x20;   input  wire        \[3:0] error\_pos,

&#x20;   output wire signed \[1:0] sample\_out

);

```



Symbol positions are numbered from 1 to 12.



When error\_enable is asserted and symbol\_pos equals a valid error\_pos, invert the sign of the carrier sample.



All four samples of the selected symbol must be inverted.



Positions 0 and 13–15 must not introduce errors.



\## 10. FSM Controller — GS



File: rtl/controller.v



```verilog

module controller #(

&#x20;   parameter \[7:0] LAST\_PIXEL = 8'd255

)(

&#x20;   input  wire       clk,

&#x20;   input  wire       rst,

&#x20;   input  wire       start,

&#x20;   input  wire       tx\_busy,

&#x20;   input  wire       rx\_valid,

&#x20;   output reg  \[7:0] pixel\_addr,

&#x20;   output wire       tx\_start,

&#x20;   output wire       write\_en,

&#x20;   output wire       busy,

&#x20;   output reg        done

);

```



Controller states:



```text

IDLE

READ\_PIXEL

ENCODE

TX\_START

WAIT\_RX

DECODE

STORE\_PIXEL

NEXT\_PIXEL

```



Controller responsibilities:



\- Wait for a start request.

\- Initialize the pixel address to zero.

\- Allow the synchronous ROM read to complete.

\- Start the BPSK transceiver when it is available.

\- Wait for rx\_valid.

\- Allow the combinational decoder output to settle.

\- Write the recovered pixel to RAM.

\- Increment the pixel address.

\- Repeat until LAST\_PIXEL has been processed.

\- Assert done and return to IDLE.



The done output remains asserted until a new transmission begins or reset is applied.



\## 11. System Integration — GS



File: rtl/hamming\_top.v



The existing top-level module will be modified to connect all image memory, Hamming, BPSK and FSM modules.



The final board-level port definitions and FPGA pin assignments will be finalized during integration.



\## 12. Integration Signal Summary



| Signal | Width | Source | Destination |

|---|---|---|---|

| pixel\_addr | 8 | Controller | ROM and RAM |

| pixel\_in | 8 | ROM | Encoder |

| codeword | 12 | Encoder | Transceiver |

| tx\_start | 1 | Controller | Transceiver |

| tx\_busy | 1 | Transceiver | Controller |

| rx\_valid | 1 | Transceiver | Controller |

| rx\_codeword | 12 | Transceiver | Decoder |

| pixel\_out | 8 | Decoder | RAM |

| syndrome | 4 | Decoder | Status logic |

| error\_detected | 1 | Decoder | Status logic |

| write\_en | 1 | Controller | RAM |

| done | 1 | Controller | Status logic |



\## 13. Interface Change Policy



Members must communicate proposed interface changes to the team leader before implementation.



Any approved interface change must be reflected in this document and communicated to affected members.

