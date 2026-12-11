
`timescale 1ns / 1ps

module tb_fpga_top;

    // Virtual FPGA inputs and outputs
    reg [7:0] sw;
    wire [15:0] led;

    // Loop variables
    integer d, p, e;

    // Test counters
    integer failures;
    integer total_tests;

    // Expected outputs
    reg [2:0] expected_syndrome;
    reg [6:0] expected_codeword;

    // Instantiate the FPGA top-level module
    hamming_top uut (
        .sw(sw),
        .led(led)
    );

    initial begin

        failures = 0;
        total_tests = 0;

        // Test all 16 input data combinations
        for (d = 0; d < 16; d = d + 1) begin

            // Calculate expected Hamming codeword
            expected_codeword[0] = d[0] ^ d[1] ^ d[3];
            expected_codeword[1] = d[0] ^ d[2] ^ d[3];
            expected_codeword[2] = d[0];
            expected_codeword[3] = d[1] ^ d[2] ^ d[3];
            expected_codeword[4] = d[1];
            expected_codeword[5] = d[2];
            expected_codeword[6] = d[3];

            // Test all error positions (0 to 7)
            for (p = 0; p < 8; p = p + 1) begin

                // Test error disabled and enabled
                for (e = 0; e < 2; e = e + 1) begin

                    // Apply virtual switch inputs
                    sw = {e[0], p[2:0], d[3:0]};

                    // Calculate expected syndrome
                    expected_syndrome =
                        e ? p[2:0] : 3'b000;

                    // Allow outputs to settle
                    #10;

                    total_tests = total_tests + 1;

                    // Verify all FPGA LED outputs
                    if (
                        (led[6:0] !== expected_codeword) ||
                        (led[10:7] !== d[3:0]) ||
                        (led[13:11] !== expected_syndrome) ||
                        (led[14] !==
                            (expected_syndrome != 0)) ||
                        (led[15] !== 1'b1)
                    ) begin

                        failures = failures + 1;

                        $display(
                            "FAIL: Data=%b Position=%d Enable=%d",
                            d[3:0], p, e
                        );

                    end

                end
            end
        end

        // Display final test summary
        $display("--------------------------------");
        $display("FPGA INTEGRATION TEST RESULTS");
        $display("--------------------------------");
        $display("Total tests : %0d", total_tests);
        $display("Passed      : %0d",
                 total_tests - failures);
        $display("Failed      : %0d", failures);

        if (failures == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("--------------------------------");

        $finish;

    end

endmodule
