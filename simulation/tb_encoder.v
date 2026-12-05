
`timescale 1ns/1ps

module tb_encoder;

    reg  [7:0] data_in;
    wire [11:0] codeword;

    reg  [11:0] expected;
    reg  [3:0] parity;
    integer i;
    integer failures;

    hamming_encoder uut (
        .data_in(data_in),
        .codeword(codeword)
    );

    initial begin
        failures = 0;

        $display("======================================");
        $display("HAMMING (12,8) ENCODER TEST");
        $display("Testing all 256 possible inputs");
        $display("======================================");

        for (i = 0; i < 256; i = i + 1) begin

            data_in = i;

            // Independent expected parity calculation
            parity[0] = data_in[7] ^ data_in[6] ^
                        data_in[4] ^ data_in[3] ^ data_in[1];

            parity[1] = data_in[7] ^ data_in[5] ^
                        data_in[4] ^ data_in[2] ^ data_in[1];

            parity[2] = data_in[6] ^ data_in[5] ^
                        data_in[4] ^ data_in[0];

            parity[3] = data_in[3] ^ data_in[2] ^
                        data_in[1] ^ data_in[0];

            expected = {
                parity[0], parity[1], data_in[7],
                parity[2], data_in[6:4],
                parity[3], data_in[3:0]
            };

            #10;

            if (codeword !== expected) begin
                failures = failures + 1;
                $display("FAIL: Input=%h Expected=%b Actual=%b",
                         data_in, expected, codeword);
            end

        end

        $display("--------------------------------------");
        $display("Total inputs tested: 256");
        $display("Failed tests: %0d", failures);

        if (failures == 0)
            $display("RESULT: ALL 256 TESTS PASSED");
        else
            $display("RESULT: ENCODER TEST FAILED");

        $display("======================================");

        $finish;
    end

endmodule
