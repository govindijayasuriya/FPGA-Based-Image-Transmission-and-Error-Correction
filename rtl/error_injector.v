`timescale 1ns/1ps

// Symbol error injector for the BPSK channel.
// Each codeword bit is sent as one BPSK symbol (4 carrier samples).
// To corrupt a bit, every sample of that symbol is inverted.
// Inverting the carrier is a 180 degree phase shift, so the
// demodulator reads that symbol as the opposite bit.

module error_injector (
    input  wire signed [1:0] sample_in,     // carrier sample from the modulator
    input  wire        [3:0] symbol_pos,    // symbol being sent now (1-12)
    input  wire              error_enable,  // 1 = inject error, 0 = pass through
    input  wire        [3:0] error_pos,     // symbol to corrupt (1-12), 0 = no error
    output wire signed [1:0] sample_out     // sample after the channel
);

    // a 12-bit codeword only has positions 1 to 12
    // 0 and 13-15 must never cause an error
    wire valid_pos;
    assign valid_pos = (error_pos >= 4'd1) && (error_pos <= 4'd12);

    // flip only the samples that belong to the selected symbol
    wire flip;
    assign flip = error_enable && valid_pos && (symbol_pos == error_pos);

    // -sample_in turns +1 into -1 and -1 into +1 (0 stays 0)
    assign sample_out = flip ? -sample_in : sample_in;

endmodule
