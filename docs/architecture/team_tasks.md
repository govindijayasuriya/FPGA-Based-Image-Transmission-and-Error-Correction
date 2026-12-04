\# Team Responsibilities



\## Member GS — Team Leader, FSM and FPGA Integration



Branch: feature/fsm-integration



\### Responsibilities



\- Manage the GitHub repository and common development branch.

\- Define the system architecture and module interfaces.

\- Design and implement the FSM controller.

\- Develop the FSM testbench.

\- Modify the existing top-level module.

\- Integrate all team members' modules.

\- Modify the existing integration testbenches.

\- Update FPGA clock and pin constraints.

\- Perform Vivado simulation, synthesis and implementation.

\- Perform timing analysis and DRC verification.

\- Generate the final bitstream.

\- Coordinate FPGA hardware testing.



\### Assigned Files



\- rtl/controller.v

\- rtl/hamming\_top.v

\- simulation/tb\_controller.v

\- simulation/tb\_top.v

\- simulation/tb\_fpga\_top.v

\- constraints/nexys\_a7.xdc

\- README.md



\## Member PJ — Image Processing and Memory



Branch: feature/image-conversion



\### Responsibilities



\- Convert an input image to grayscale.

\- Resize the image to 16 x 16 pixels.

\- Convert pixel values into hexadecimal format.

\- Generate the image memory initialization file.

\- Implement image ROM.

\- Implement reconstructed image RAM.

\- Develop memory testbenches.

\- Convert recovered hexadecimal pixel values into an image.

\- Compare original and reconstructed images.

\- Calculate pixel mismatch count and reconstruction accuracy.

\- Coordinate simulation memory export and eventual hardware image readout with GS.



\### Assigned Files



\- scripts/image\_to\_hex.py

\- scripts/hex\_to\_image.py

\- scripts/compare\_images.py

\- images/memory/image.mem

\- rtl/image\_rom.v

\- rtl/image\_ram.v

\- simulation/tb\_image\_memory.v



\## Member SS — Hamming(12,8) Encoder and Decoder



Branch: feature/hamming12



\### Responsibilities



\- Study the existing Hamming(7,4) implementation.

\- Modify the existing encoder to accept eight-bit data.

\- Generate four even-parity bits.

\- Produce twelve-bit Hamming codewords.

\- Modify the existing decoder.

\- Implement four-bit syndrome calculation.

\- Implement single-bit error correction.

\- Extract the original eight-bit pixel.

\- Handle invalid correction positions safely.

\- Update encoder and decoder testbenches.

\- Verify all 256 encoder input values.

\- Verify 3,328 clean and single-error decoder cases.



\### Assigned Files



\- rtl/hamming\_encoder.v

\- rtl/hamming\_decoder.v

\- simulation/tb\_encoder.v

\- simulation/tb\_decoder.v

\- docs/decoder\_documentation.md



\## Member AH — BPSK Communication and Error Injection



Branch: feature/bpsk-channel



\### Responsibilities



\- Study BPSK modulation and demodulation.

\- Implement twelve-bit codeword serialization.

\- Generate four signed carrier samples per symbol.

\- Implement the internal digital wire channel.

\- Modify the existing error injector to support symbol inversion.

\- Implement coherent BPSK demodulation.

\- Reconstruct the received twelve-bit codeword.

\- Implement the transceiver handshake.

\- Develop BPSK and error injector testbenches.

\- Verify transmission with and without controlled errors.



\### Assigned Files



\- rtl/bpsk\_modulator.v

\- rtl/bpsk\_demodulator.v

\- rtl/bpsk\_channel.v

\- rtl/bpsk\_transceiver.v

\- rtl/error\_injector.v

\- simulation/tb\_bpsk.v

\- simulation/tb\_error\_injector.v

\- docs/error\_injector\_documentation.md



\## Team Development Rules



1\. All members must synchronize with feature/image-transmission before beginning development.

2\. Members must work on their assigned branches.

3\. Members must follow module\_interfaces.md.

4\. Members must not modify another member's assigned files without coordination.

5\. Every module must have a testbench.

6\. Commit messages must describe the completed changes.

7\. Members must push their changes to GitHub.

8\. The team leader reviews and integrates completed modules.

9\. Existing Vivado project files will be reused.

10\. Generated Vivado temporary files must not be committed.



\## Integration Order



1\. Hamming(12,8) encoder and decoder.

2\. BPSK communication and symbol error injection.

3\. Single-pixel transmission.

4\. Image ROM and RAM.

5\. FSM-controlled complete image transmission.

6\. System verification.

7\. FPGA implementation and hardware demonstration.



Individual module development may proceed simultaneously.

