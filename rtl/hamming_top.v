
`timescale 1ns / 1ps

module hamming_top (
    input  wire [7:0] sw,
    output wire [15:0] led
);

    // Internal signals
    wire [3:0] data_in;
    wire [3:0] data_out;

    wire [6:0] codeword;
    wire [6:0] received;
    wire [6:0] corrected;

    wire [2:0] syndrome;
    wire [2:0] error_pos;

    wire error_enable;
    wire error_detected;

    // Input switch connections
    assign data_in = sw[3:0];
    assign error_pos = sw[6:4];
    assign error_enable = sw[7];

    // Instantiate Hamming encoder
    hamming_encoder encoder_inst (
        .data_in(data_in),
        .codeword(codeword)
    );

    // Instantiate error injector
    error_injector injector_inst (
        .codeword(codeword),
        .error_pos(error_pos),
        .error_enable(error_enable),
        .received(received)
    );

    // Instantiate Hamming decoder
    hamming_decoder decoder_inst (
        .received(received),
        .syndrome(syndrome),
        .error_detected(error_detected),
        .corrected(corrected),
        .data_out(data_out)
    );

    // Output LED connections
    assign led[6:0] = codeword;
    assign led[10:7] = data_out;
    assign led[13:11] = syndrome;
    assign led[14] = error_detected;

    // Check whether original and recovered data match
    assign led[15] = (data_in == data_out);

endmodule
