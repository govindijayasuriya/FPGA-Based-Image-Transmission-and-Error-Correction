
`timescale 1ns / 1ps

module tb_decoder;

    // Testbench inputs
    reg [6:0] received;

    // Decoder outputs
    wire [2:0] syndrome;
    wire error_detected;
    wire [6:0] corrected;
    wire [3:0] data_out;

    // Variables for testing
    reg [3:0] original_data;
    reg [6:0] original_codeword;
    reg [6:0] expected_corrected;
    reg [2:0] expected_syndrome;

    integer d;
    integer p;
    integer failures;

    // Instantiate decoder
    hamming_decoder uut (
        .received(received),
        .syndrome(syndrome),
        .error_detected(error_detected),
        .corrected(corrected),
        .data_out(data_out)
    );

    initial begin

        failures = 0;

        // Test all 16 data combinations
        for (d = 0; d < 16; d = d + 1) begin

            original_data = d;

            // Generate original Hamming codeword
            original_codeword[0] =
                original_data[0] ^
                original_data[1] ^
                original_data[3];

            original_codeword[1] =
                original_data[0] ^
                original_data[2] ^
                original_data[3];

            original_codeword[2] = original_data[0];

            original_codeword[3] =
                original_data[1] ^
                original_data[2] ^
                original_data[3];

            original_codeword[4] = original_data[1];
            original_codeword[5] = original_data[2];
            original_codeword[6] = original_data[3];

            // Test no error and positions 1 to 7
            for (p = 0; p < 8; p = p + 1) begin

                received = original_codeword;
                expected_corrected = original_codeword;

                // Introduce one error when p is nonzero
                if (p != 0) begin
                    received[p - 1] =
                        ~received[p - 1];
                end

                expected_syndrome = p;

                #10;

                // Check all decoder outputs
                if (
                    (syndrome !== expected_syndrome) ||
                    (corrected !== expected_corrected) ||
                    (data_out !== original_data) ||
                    (error_detected !== (p != 0))
                ) begin

                    failures = failures + 1;

                    $display(
                        "FAIL: Data=%b Position=%0d",
                        original_data, p
                    );

                    $display(
                        "Received=%b Syndrome=%b Corrected=%b DataOut=%b",
                        received, syndrome, corrected, data_out
                    );

                end

            end

        end

        // Final result
        if (failures == 0)
            $display("PASS: All 128 decoder test cases passed.");
        else
            $display("FAIL: %0d test cases failed.", failures);

        $finish;

    end

endmodule
