`timescale 1ns/1ps

// Internal digital wire channel.
// The transmitter and receiver are on the same FPGA, so the channel is
// just a wire. The only "noise" is the controlled error from the
// symbol error injector.

module bpsk_channel (
    input  wire signed [1:0] tx_sample,     // sample from the modulator
    input  wire        [3:0] symbol_pos,    // symbol number of this sample (1-12)
    input  wire              error_enable,
    input  wire        [3:0] error_pos,
    output wire signed [1:0] rx_sample      // sample given to the demodulator
);

    error_injector injector_inst (
        .sample_in(tx_sample),
        .symbol_pos(symbol_pos),
        .error_enable(error_enable),
        .error_pos(error_pos),
        .sample_out(rx_sample)
    );

endmodule
