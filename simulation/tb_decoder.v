
`timescale 1ns/1ps

module tb_decoder;

    reg  [11:0] codeword_in;
    wire [7:0] data_out;
    wire [3:0] syndrome;
    wire error_detected;

    reg [11:0] original_codeword;
    reg [11:0] received_codeword;
    reg [7:0] original_data;

    integer d;
    integer p;
    integer failures;
    integer tests;

    // Reference encoder for independent test generation
    function [11:0] make_codeword;
        input [7:0] d_in;
        reg p1, p2, p4, p8;
        begin
            p1 = d_in[7] ^ d_in[6] ^
                 d_in[4] ^ d_in[3] ^ d_in[1];

            p2 = d_in[7] ^ d_in[5] ^
                 d_in[4] ^ d_in[2] ^ d_in[1];

            p4 = d_in[6] ^ d_in[5] ^
                 d_in[4] ^ d_in[0];

            p8 = d_in[3] ^ d_in[2] ^
                 d_in[1] ^ d_in[0];

            make_codeword = {
                p1, p2, d_in[7], p4,
                d_in[6:4], p8, d_in[3:0]
            };
        end
    endfunction

    // Decoder under test
    hamming_decoder uut (
        .codeword_in(codeword_in),
        .data_out(data_out),
        .syndrome(syndrome),
        .error_detected(error_detected)
    );

    initial begin
        failures = 0;
        tests = 0;

        $display("======================================");
        $display("HAMMING (12,8) DECODER TEST");
        $display("Testing 256 data values");
        $display("Testing no error + 12 error positions");
        $display("======================================");

        for (d = 0; d < 256; d = d + 1) begin

            original_data = d;
            original_codeword = make_codeword(d);

            for (p = 0; p <= 12; p = p + 1) begin

                received_codeword = original_codeword;

                // Inject one error at position p
                if (p != 0)
                    received_codeword[12-p] =
                        ~received_codeword[12-p];

                codeword_in = received_codeword;

                #10;

                tests = tests + 1;

                if (
                    (data_out !== original_data) ||
                    (syndrome !== p[3:0]) ||
                    (error_detected !== (p != 0))
                ) begin

                    failures = failures + 1;

                    $display(
                        "FAIL: Data=%h Position=%0d",
                        original_data, p
                    );

                    $display(
                        "Received=%b Syndrome=%b DataOut=%b",
                        codeword_in, syndrome, data_out
                    );
                end

            end
        end

        $display("--------------------------------------");
        $display("Total tests: %0d", tests);
        $display("Failed tests: %0d", failures);

        if ((failures == 0) && (tests == 3328))
            $display("RESULT: ALL 3328 TESTS PASSED");
        else
            $display("RESULT: DECODER TEST FAILED");

        $display("======================================");

        $finish;
    end

endmodule
