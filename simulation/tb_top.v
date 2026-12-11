
`timescale 1ns / 1ps

module tb_top;

    // ==========================================
    // 1. Testbench signals
    // ==========================================

    reg clk;
    reg rst;
    reg start;

    reg       error_enable;
    reg [3:0] error_pos;
    reg       correction_enable;

    reg  [5:0] read_addr;
    wire [7:0] read_pixel;

    wire       busy;
    wire       done;
    wire [3:0] syndrome;
    wire       error_detected;

    // Reference image memory
    reg [7:0] original_image [0:63];

    // Verification counters
    integer passed_checks;
    integer failed_checks;
    integer tx_count;
    integer rx_count;
    integer write_count;
    integer scenario_count;
    integer p;

    reg monitor_enable;
    reg [3:0] expected_syndrome;
    reg [11:0] expected_rx_codeword;

    // ==========================================
    // 2. Device under test
    // ==========================================

    hamming_top uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .error_enable(error_enable),
        .error_pos(error_pos),
        .correction_enable(correction_enable),
        .read_addr(read_addr),
        .read_pixel(read_pixel),
        .busy(busy),
        .done(done),
        .syndrome(syndrome),
        .error_detected(error_detected)
    );

    // ==========================================
    // 3. Clock generation: 100 MHz
    // ==========================================

    initial clk = 1'b0;

    always #5 clk = ~clk;

    // ==========================================
    // 4. Automatic verification task
    // ==========================================

    task check;
        input condition;
        input [8*100-1:0] message;

        begin
            if (condition === 1'b1) begin
                passed_checks = passed_checks + 1;
            end
            else begin
                failed_checks = failed_checks + 1;

                $display(
                    "FAIL at %0t: %0s",
                    $time, message
                );
            end
        end
    endtask

    // ==========================================
    // 5. Expected data-bit error mask
    // ==========================================

    function [7:0] data_error_mask;
        input [3:0] position;

        begin
            case (position)
                4'd3:  data_error_mask = 8'h80;
                4'd5:  data_error_mask = 8'h40;
                4'd6:  data_error_mask = 8'h20;
                4'd7:  data_error_mask = 8'h10;
                4'd9:  data_error_mask = 8'h08;
                4'd10: data_error_mask = 8'h04;
                4'd11: data_error_mask = 8'h02;
                4'd12: data_error_mask = 8'h01;

                default:
                    data_error_mask = 8'h00;
            endcase
        end
    endfunction

    // ==========================================
    // 6. Monitor integrated system operation
    // ==========================================

    always @(posedge clk) begin

        if (monitor_enable && !rst) begin

            // Monitor transmission requests

            if (uut.tx_start) begin

                check(
                    tx_count < 64,
                    "Transmission count within range"
                );

                check(
                    uut.pixel_addr === tx_count[7:0],
                    "Sequential transmission address"
                );

                if (tx_count < 64) begin
                    check(
                        uut.pixel_in ===
                        original_image[tx_count],
                        "Correct original pixel at encoder"
                    );
                end

                check(
                    uut.tx_busy === 1'b0,
                    "Transceiver available at start"
                );

                expected_rx_codeword = uut.codeword;

                if (expected_syndrome != 4'd0) begin
                    expected_rx_codeword[
                        12 - expected_syndrome
                    ] = ~expected_rx_codeword[
                        12 - expected_syndrome
                    ];
                end

                tx_count = tx_count + 1;
            end

            // Monitor received codewords

            if (uut.rx_valid) begin

                check(
                    rx_count < tx_count,
                    "Reception follows transmission"
                );

                check(
                    uut.rx_codeword ===
                    expected_rx_codeword,
                    "Received codeword matches expected"
                );

                check(
                    syndrome === expected_syndrome,
                    "Correct syndrome"
                );

                check(
                    error_detected ===
                    (expected_syndrome != 4'd0),
                    "Correct error detection"
                );

                if (rx_count < 64) begin
                    check(
                        uut.corrected_pixel ===
                        original_image[rx_count],
                        "Decoder recovers original pixel"
                    );
                end

                rx_count = rx_count + 1;
            end

            // Monitor memory writes

            if (uut.safe_write_en) begin

                check(
                    write_count < rx_count,
                    "Memory write follows reception"
                );

                check(
                    write_count < 64,
                    "Memory write count within range"
                );

                check(
                    uut.pixel_addr === write_count[7:0],
                    "Sequential RAM write address"
                );

                write_count = write_count + 1;
            end

        end
    end

    // ==========================================
    // 7. Execute one complete image scenario
    // ==========================================

    task run_scenario;

        input inject_error;
        input [3:0] position;
        input enable_correction;

        input [8*80-1:0] scenario_name;
        input [8*100-1:0] output_filename;

        integer i;
        integer wait_cycles;
        integer exact_pixels;
        integer expected_pixels;
        integer failures_before;
        integer file_handle;

        reg [7:0] expected_pixel;

        begin

            // Configure the new scenario
            @(negedge clk);

            failures_before = failed_checks;

            tx_count = 0;
            rx_count = 0;
            write_count = 0;

            exact_pixels = 0;
            expected_pixels = 0;
            wait_cycles = 0;
            file_handle = 0;

            error_enable = inject_error;
            error_pos = position;
            correction_enable = enable_correction;

            if (inject_error &&
                position >= 1 &&
                position <= 12)
                expected_syndrome = position;
            else
                expected_syndrome = 4'd0;

            scenario_count = scenario_count + 1;

            $display("");
            $display(
                "========================================"
            );
            $display(
                "SCENARIO %0d: %0s",
                scenario_count, scenario_name
            );
            $display(
                "Error enable=%b Position=%0d Correction=%b",
                inject_error,
                position,
                enable_correction
            );

            check(
                busy === 1'b0,
                "System idle before new operation"
            );

            // Start image transmission

            monitor_enable = 1'b1;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            check(
                busy === 1'b1,
                "Busy asserted after start"
            );

            check(
                done === 1'b0,
                "Done cleared after start"
            );

            // Wait for completion with timeout

            while ((done !== 1'b1) &&
                   (wait_cycles < 10000)) begin

                @(negedge clk);

                wait_cycles = wait_cycles + 1;
            end

            if (done !== 1'b1) begin
                failed_checks = failed_checks + 1;

                $display("FAIL: Image transmission timeout");
                $finish;
            end

            monitor_enable = 1'b0;

            check(
                busy === 1'b0,
                "System returns to idle"
            );

            check(
                tx_count == 64,
                "Exactly 64 transmissions"
            );

            check(
                rx_count == 64,
                "Exactly 64 receptions"
            );

            check(
                write_count == 64,
                "Exactly 64 memory writes"
            );

            check(
                uut.pixel_addr === 8'd63,
                "Final pixel address is 63"
            );

            // Open optional image output file

            if (output_filename != 0) begin

                file_handle = $fopen(
                    output_filename, "w"
                );

                if (file_handle == 0) begin
                    failed_checks = failed_checks + 1;

                    $display(
                        "FAIL: Cannot open image output file"
                    );

                    $finish;
                end

            end

            // Read all 64 reconstructed pixels

            for (i = 0; i < 64; i = i + 1) begin

                @(negedge clk);

                read_addr = i[5:0];

                // RAM read is synchronous
                @(posedge clk);
                #1;

                expected_pixel = original_image[i];

                if (!enable_correction &&
                    expected_syndrome != 0) begin

                    expected_pixel =
                        original_image[i] ^
                        data_error_mask(position);
                end

                check(
                    read_pixel === expected_pixel,
                    "RAM pixel matches expected result"
                );

                if (read_pixel === expected_pixel)
                    expected_pixels = expected_pixels + 1;

                if (read_pixel === original_image[i])
                    exact_pixels = exact_pixels + 1;

                // Display the first pixel in detail

                if (i == 0) begin
                    $display(
                        "Pixel 0: Original=%02h Expected=%02h Received=%02h",
                        original_image[i],
                        expected_pixel,
                        read_pixel
                    );
                end

                // Export reconstructed image pixel

                if (file_handle != 0)
                    $fdisplay(
                        file_handle, "%02h", read_pixel
                    );

            end

            if (file_handle != 0)
                $fclose(file_handle);

            check(
                expected_pixels == 64,
                "All pixels match scenario expectation"
            );

            if (!enable_correction &&
                expected_syndrome != 0 &&
                data_error_mask(position) != 0) begin

                check(
                    exact_pixels == 0,
                    "All pixels corrupted as expected"
                );

            end
            else begin

                check(
                    exact_pixels == 64,
                    "All original pixels recovered"
                );

            end

            $display("Transmissions: %0d", tx_count);
            $display("Receptions   : %0d", rx_count);
            $display("RAM writes   : %0d", write_count);

            $display(
                "Expected pixel matches: %0d / 64",
                expected_pixels
            );

            $display(
                "Exact original matches: %0d / 64",
                exact_pixels
            );

            $display(
                "Original pixel recovery: %0.2f%%",
                (100.0 * exact_pixels) / 64.0
            );

            $display(
                "Wait cycles: %0d",
                wait_cycles
            );

            if (failed_checks == failures_before)
                $display("SCENARIO RESULT: PASS");
            else
                $display("SCENARIO RESULT: FAIL");

        end

    endtask

    // ==========================================
    // 8. Main simulation sequence
    // ==========================================

    initial begin

        rst = 1'b1;
        start = 1'b0;

        error_enable = 1'b0;
        error_pos = 4'd0;
        correction_enable = 1'b1;

        read_addr = 6'd0;

        passed_checks = 0;
        failed_checks = 0;

        tx_count = 0;
        rx_count = 0;
        write_count = 0;
        scenario_count = 0;

        monitor_enable = 1'b0;
        expected_syndrome = 4'd0;
        expected_rx_codeword = 12'd0;

        $readmemh(
            "image_8x8.mem",
            original_image
        );

        $display("");
        $display(
            "INTEGRATED HAMMING BPSK IMAGE SYSTEM TEST"
        );

        // Verify reference image initialization

        check(
            original_image[0] === 8'h42,
            "Reference image first pixel"
        );

        check(
            original_image[63] === 8'h85,
            "Reference image last pixel"
        );

        repeat (5) @(negedge clk);

        rst = 1'b0;

        // Scenario 1: Normal transmission

        run_scenario(
            1'b0,
            4'd0,
            1'b1,
            "Normal transmission",
            "received_no_error.mem"
        );

        // Scenario 2: Error without correction

        run_scenario(
            1'b1,
            4'd6,
            1'b0,
            "Error without correction",
            "received_uncorrected.mem"
        );

        // Scenario 3: Error with correction

        run_scenario(
            1'b1,
            4'd6,
            1'b1,
            "Error with correction",
            "received_corrected.mem"
        );

        // All valid single-bit error positions

        for (p = 1; p <= 12; p = p + 1) begin

            run_scenario(
                1'b1,
                p[3:0],
                1'b1,
                "Valid error position test",
                0
            );

        end

        // Invalid position zero

        run_scenario(
            1'b1,
            4'd0,
            1'b1,
            "Invalid error position 0",
            0
        );

        // Invalid positions 13, 14 and 15

        for (p = 13; p <= 15; p = p + 1) begin

            run_scenario(
                1'b1,
                p[3:0],
                1'b1,
                "Invalid error position test",
                0
            );

        end

        // Disabled injector with valid position

        run_scenario(
            1'b0,
            4'd6,
            1'b1,
            "Disabled error injector test",
            0
        );

        // Final verification summary

        $display("");
        $display(
            "========================================"
        );
        $display("INTEGRATED SYSTEM TEST SUMMARY");
        $display(
            "========================================"
        );

        $display(
            "Total scenarios : %0d",
            scenario_count
        );

        $display(
            "Total pixels    : %0d",
            scenario_count * 64
        );

        $display(
            "Passed checks   : %0d",
            passed_checks
        );

        $display(
            "Failed checks   : %0d",
            failed_checks
        );

        if (failed_checks == 0)
            $display(
                "RESULT: ALL INTEGRATED TESTS PASSED"
            );
        else
            $display(
                "RESULT: INTEGRATED TEST FAILED"
            );

        $display(
            "========================================"
        );

        $finish;

    end

    // ==========================================
    // 9. Global simulation timeout
    // ==========================================

    initial begin

        #2000000;

        $display("FAIL: GLOBAL SIMULATION TIMEOUT");

        $finish;

    end

endmodule
