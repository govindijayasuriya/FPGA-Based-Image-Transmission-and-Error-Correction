\# System Architecture



\## Project Title



FPGA-Based Reliable Image Transmission Using Hamming Error Correction, BPSK Modulation and FSM Control



\## 1. Project Background



The initial project implemented a Hamming(7,4) encoder, error injector and decoder using Verilog.



Behavioral simulation, post-synthesis functional simulation, synthesis, implementation, routing verification and bitstream generation have been completed.



The next development phase extends the existing system to support grayscale image transmission using Hamming(12,8), digital BPSK modulation and FSM-based control.



\## 2. Project Objectives



\- Extend the existing Hamming(7,4) encoder and decoder to Hamming(12,8).

\- Support eight-bit grayscale image pixels.

\- Implement digital BPSK modulation and demodulation.

\- Introduce controlled single-symbol transmission errors.

\- Detect and correct single-bit errors.

\- Store original and recovered image pixels.

\- Automate image transmission using an FSM controller.

\- Verify reconstructed image accuracy.

\- Implement the complete system on the Nexys A7-100T FPGA.



\## 3. System Architecture



```text

Original Grayscale Image

&#x20;         |

&#x20;         v

&#x20;     Image ROM

&#x20;         |

&#x20;      8 bits

&#x20;         |

&#x20;         v

&#x20;  Hamming(12,8) Encoder

&#x20;         |

&#x20;      12 bits

&#x20;         |

&#x20;         v

&#x20;    BPSK Modulator

&#x20;         |

&#x20;  Digital Carrier Samples

&#x20;         |

&#x20;         v

&#x20;  Wire Channel and Error Injector

&#x20;         |

&#x20;         v

&#x20;    BPSK Demodulator

&#x20;         |

&#x20;      12 bits

&#x20;         |

&#x20;         v

&#x20;  Hamming(12,8) Decoder

&#x20;         |

&#x20;       8 bits

&#x20;         |

&#x20;         v

&#x20;      Image RAM

&#x20;         |

&#x20;         v

&#x20;  Reconstructed Image

```



The FSM controller coordinates memory addressing, transmission initiation, reception completion and recovered pixel storage.



\## 4. Technical Specifications



| Parameter | Specification |

|---|---|

| FPGA | Nexys A7-100T |

| FPGA Part | xc7a100tcsg324-1 |

| HDL | Verilog |

| Development Tool | Vivado 2026.2 |

| Image Type | Grayscale |

| Initial Image Size | 16 x 16 pixels |

| Total Pixels | 256 |

| Pixel Width | 8 bits |

| Error Correction | Hamming(12,8) |

| Parity | Even parity |

| Modulation | Digital sampled BPSK |

| Samples per Symbol | 4 |

| Samples per Codeword | 48 |

| Channel | Internal FPGA wire |

| Clock Frequency | 100 MHz |

| Reset | Synchronous active-high |

| Memory Address Width | 8 bits |

| Error Correction Capability | One bit per codeword |



\## 5. Development Approach



The existing GitHub repository and Vivado project will be extended directly.



Existing Hamming encoder, decoder, error injector, top-level module, testbenches and constraints will be modified as necessary.



New modules will be added for image memory, BPSK communication and FSM control.



\## 6. Verification Strategy



1\. Independently verify the extended Hamming encoder and decoder.

2\. Verify BPSK modulation and demodulation.

3\. Verify controlled symbol error injection.

4\. Verify image ROM and RAM.

5\. Verify FSM operation.

6\. Integrate and test single-pixel transmission.

7\. Verify complete image transmission.

8\. Compare original and reconstructed images.

9\. Perform synthesis, implementation and timing analysis.

10\. Generate the updated bitstream and perform hardware testing.



\## 7. Project Scope and Limitations



The transmitter and receiver operate on the same FPGA.



The BPSK system uses digital carrier samples rather than an external analog carrier.



Image compression is not included.



Hamming(12,8) guarantees correction of single-bit errors only.



The physical FPGA image readout method remains to be finalized.



Physical testing of the initial Hamming(7,4) implementation is pending.

