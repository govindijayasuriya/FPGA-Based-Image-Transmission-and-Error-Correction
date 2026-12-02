`timescale 1ns/1ps

// Full system test: encoder -> error injector -> decoder
// Connects the three modules directly, so it can run before
// top_module.v is finished.

module tb_top;

    reg  [3:0] data_in;
    reg  [2:0] error_pos;
    reg        error_enable;

    wire [6:0] codeword;
    wire [6:0] received;
    wire [2:0] syndrome;
    wire       error_detected;
    wire [6:0] corrected;
    wire [3:0] data_out;

    hamming_encoder encoder_inst (
        .data_in(data_in),
        .codeword(codeword)
    );

    error_injector injector_inst (
        .codeword(codeword),
        .error_pos(error_pos),
        .error_enable(error_enable),
        .received(received)
    );

    hamming_decoder decoder_inst (
        .received(received),
        .syndrome(syndrome),
        .error_detected(error_detected),
        .corrected(corrected),
        .data_out(data_out)
    );

    integer d, p, e;
    integer errors;
    integer total;
    reg [2:0] expected_syndrome;

    initial begin

        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);

        errors = 0;
        total  = 0;

        $display("Full System Test (Encoder -> Injector -> Decoder)");
        $display("-------------------------------------------------");
        $display("data en pos | codeword received syn | corrected data_out | result");

        for (d = 0; d < 16; d = d + 1) begin
            for (e = 0; e < 2; e = e + 1) begin
                for (p = 0; p < 8; p = p + 1) begin

                    data_in      = d;
                    error_enable = e;
                    error_pos    = p;
                    #10;

                    total = total + 1;

                    if (error_enable)
                        expected_syndrome = error_pos;
                    else
                        expected_syndrome = 3'b000;

                    // syndrome must point to the flipped bit,
                    // corrected word must equal the original codeword,
                    // and recovered data must equal the input data
                    if (syndrome   === expected_syndrome &&
                        corrected  === codeword &&
                        data_out   === data_in) begin
                        $display("%b  %b   %0d  | %b  %b  %b | %b   %b   | PASS",
                                 data_in, error_enable, error_pos, codeword,
                                 received, syndrome, corrected, data_out);
                    end
                    else begin
                        $display("%b  %b   %0d  | %b  %b  %b | %b   %b   | FAIL",
                                 data_in, error_enable, error_pos, codeword,
                                 received, syndrome, corrected, data_out);
                        errors = errors + 1;
                    end

                end
            end
        end

        $display("-------------------------------------------------");
        if (errors == 0)
            $display("PASS: All %0d cases passed.", total);
        else
            $display("FAIL: %0d of %0d cases failed.", errors, total);

        $finish;

    end

endmodule
