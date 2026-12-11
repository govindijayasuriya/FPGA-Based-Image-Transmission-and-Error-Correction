
`timescale 1ns / 1ps

module tb_nexys_a7_top;

    // ==========================================
    // 1. Simulation configuration
    // ==========================================

    localparam integer DEBOUNCE_CYCLES = 8;
    localparam integer TIMEOUT_CYCLES = 10000;

    reg clk;
    reg btnC;
    reg btnU;
    reg [11:0] sw;

    wire [15:0] led;

    reg [7:0] original_image [0:63];

    integer total_checks;
    integer failures;
    integer start_count;
    integer saved_start_count;
    integer p;

    // ==========================================
    // 2. Device under test
    // ==========================================

    fpga_top #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) uut (
        .clk(clk),
        .btnC(btnC),
        .btnU(btnU),
        .sw(sw),
        .led(led)
    );

    // ==========================================
    // 3. Generate 100 MHz clock
    // ==========================================

    initial clk = 1'b0;

    always #5 clk = ~clk;

    // Count accepted start pulses
    always @(posedge clk) begin
        if (uut.start === 1'b1)
            start_count = start_count + 1;
    end

    // ==========================================
    // 4. Wait for clock cycles
    // ==========================================

    task wait_cycles;
        input integer cycles;
        integer k;
        begin
            for (k = 0; k < cycles; k = k + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    // ==========================================
    // 5. Automated verification task
    // ==========================================

    task check;
        input condition;
        input [8*120-1:0] message;
        begin
            total_checks = total_checks + 1;

            if (condition !== 1'b1) begin
                failures = failures + 1;
                $display("FAIL: %0s at %0t",
                         message, $time);
            end
        end
    endtask

    // ==========================================
    // 6. Configure transmission
    // ==========================================

    task configure;
        input inject_error;
        input enable_correction;
        input [3:0] error_position;
        begin
            @(negedge clk);

            sw[10]  = inject_error;
            sw[11]  = enable_correction;
            sw[9:6] = error_position;

            wait_cycles(5);
        end
    endtask

    // ==========================================
    // 7. Press and release start button
    // ==========================================

    task press_start;
        begin
            @(negedge clk);
            btnC = 1'b1;

            wait_cycles(DEBOUNCE_CYCLES + 5);

            @(negedge clk);
            btnC = 1'b0;

            wait_cycles(DEBOUNCE_CYCLES + 5);
        end
    endtask

    // ==========================================
    // 8. Wait for image transmission
    // ==========================================

    task wait_done;
        integer timeout;
        begin
            timeout = 0;

            while ((led[14] !== 1'b1) &&
                   (timeout < TIMEOUT_CYCLES)) begin

                wait_cycles(1);
                timeout = timeout + 1;
            end

            check(led[14] === 1'b1,
                  "Transmission completed");

            check(led[13] === 1'b0,
                  "Busy cleared after completion");

            if (led[14] !== 1'b1) begin
                $display("FATAL: Transmission timeout");
                $finish;
            end
        end
    endtask

    // ==========================================
    // 9. Verify all 64 reconstructed pixels
    // ==========================================

    task verify_image;
        input [7:0] error_mask;
        input [3:0] expected_syndrome;

        integer addr;
        integer matching_pixels;
        reg [7:0] expected_pixel;

        begin
            matching_pixels = 0;

            for (addr = 0; addr < 64;
                 addr = addr + 1) begin

                @(negedge clk);
                sw[5:0] = addr[5:0];

                // Switch synchronization and RAM read
                wait_cycles(5);

                expected_pixel =
                    original_image[addr] ^ error_mask;

                check(
                    led[7:0] === expected_pixel,
                    "Reconstructed pixel value"
                );

                if (led[7:0] !== expected_pixel)
                    $display(
                        "Address=%0d Expected=%h Actual=%h",
                        addr, expected_pixel, led[7:0]
                    );

                if (led[7:0] === original_image[addr])
                    matching_pixels = matching_pixels + 1;

                check(
                    led[11:8] === expected_syndrome,
                    "Syndrome LED value"
                );

                check(
                    led[12] ===
                    (expected_syndrome != 4'd0),
                    "Error detected LED"
                );

                check(led[13] === 1'b0,
                      "Busy LED inactive");

                check(led[14] === 1'b1,
                      "Done LED active");

                check(led[15] === 1'b0,
                      "Reserved LED inactive");

            end

            $display(
                "Original pixel matches: %0d / 64",
                matching_pixels
            );
        end
    endtask

    // ==========================================
    // 10. Run a complete transmission scenario
    // ==========================================

    task run_image_test;
        input inject_error;
        input enable_correction;
        input [3:0] error_position;
        input [7:0] error_mask;
        input [3:0] expected_syndrome;

        begin
            configure(
                inject_error,
                enable_correction,
                error_position
            );

            saved_start_count = start_count;

            press_start;

            check(
                start_count == saved_start_count + 1,
                "Exactly one accepted start"
            );

            check(led[13] === 1'b1,
                  "Busy asserted after start");

            check(led[14] === 1'b0,
                  "Previous done status cleared");

            wait_done;

            verify_image(
                error_mask,
                expected_syndrome
            );
        end
    endtask

    // ==========================================
    // 11. Main verification sequence
    // ==========================================

    initial begin

        total_checks = 0;
        failures = 0;
        start_count = 0;

        btnC = 1'b0;
        btnU = 1'b0;
        sw = 12'd0;

        $readmemh("image_8x8.mem", original_image);

        $display("====================================");
        $display("NEXYS A7 HARDWARE INTERFACE TEST");
        $display("====================================");

        // Verify reference image was loaded
        for (p = 0; p < 64; p = p + 1) begin
            check(
                (^original_image[p]) !== 1'bx,
                "Reference pixel initialized"
            );
        end

        if (failures != 0) begin
            $display("FATAL: Reference image unavailable");
            $finish;
        end

        // --------------------------------------
        // TEST 1: Power-on reset
        // --------------------------------------

        $display("TEST 1: Power-on reset");

        wait_cycles(2);

        check(uut.rst === 1'b1,
              "Power-on reset asserted");

        check(led === 16'd0,
              "LEDs cleared during reset");

        wait_cycles(DEBOUNCE_CYCLES + 5);

        check(uut.rst === 1'b0,
              "Power-on reset released");

        check(led === 16'd0,
              "System idle after reset");

        // --------------------------------------
        // TEST 2: Start button bouncing
        // --------------------------------------

        $display("TEST 2: Start button bouncing");

        saved_start_count = start_count;

        repeat (4) begin
            @(negedge clk);
            btnC = 1'b1;
            wait_cycles(2);

            @(negedge clk);
            btnC = 1'b0;
            wait_cycles(2);
        end

        wait_cycles(DEBOUNCE_CYCLES + 5);

        check(start_count == saved_start_count,
              "Button bounce rejected");

        check(led[13] === 1'b0,
              "Bounce does not start transmission");

        // --------------------------------------
        // TEST 3: Normal transmission
        // --------------------------------------

        $display("TEST 3: Normal transmission");

        run_image_test(
            1'b0, 1'b1, 4'd0, 8'h00, 4'd0
        );

        // --------------------------------------
        // TEST 4: Corrupted transmission
        // --------------------------------------

        $display("TEST 4: Corrupted transmission");

        run_image_test(
            1'b1, 1'b0, 4'd6, 8'h20, 4'd6
        );

        // --------------------------------------
        // TEST 5: Corrected transmission
        // --------------------------------------

        $display("TEST 5: Corrected transmission");

        run_image_test(
            1'b1, 1'b1, 4'd6, 8'h00, 4'd6
        );

        // --------------------------------------
        // TEST 6: Held start button
        // --------------------------------------

        $display("TEST 6: Held start button");

        configure(1'b0, 1'b1, 4'd0);

        saved_start_count = start_count;

        @(negedge clk);
        btnC = 1'b1;

        wait_cycles(DEBOUNCE_CYCLES + 5);

        wait_done;

        wait_cycles(100);

        check(
            start_count == saved_start_count + 1,
            "Held button generates only one start"
        );

        check(led[14] === 1'b1,
              "Held button does not restart system");

        @(negedge clk);
        btnC = 1'b0;

        wait_cycles(DEBOUNCE_CYCLES + 5);

        verify_image(8'h00, 4'd0);

        // --------------------------------------
        // TEST 7: Start pressed while busy
        // --------------------------------------

        $display("TEST 7: Start pressed while busy");

        configure(1'b0, 1'b1, 4'd0);

        saved_start_count = start_count;

        press_start;

        check(led[13] === 1'b1,
              "System busy before second press");

        press_start;

        check(
            start_count == saved_start_count + 1,
            "Start ignored while busy"
        );

        wait_done;

        verify_image(8'h00, 4'd0);

        // --------------------------------------
        // TEST 8: Configuration changes while busy
        // --------------------------------------

        $display("TEST 8: Configuration stability");

        configure(1'b1, 1'b1, 4'd6);

        press_start;

        check(led[13] === 1'b1,
              "System busy before switch change");

        configure(1'b0, 1'b0, 4'd12);

        wait_done;

        verify_image(8'h00, 4'd6);

        // --------------------------------------
        // TEST 9: Reset during transmission
        // --------------------------------------

        $display("TEST 9: Reset during transmission");

        configure(1'b1, 1'b0, 4'd6);

        press_start;

        wait_cycles(100);

        check(led[13] === 1'b1,
              "System busy before reset");

        @(negedge clk);
        btnU = 1'b1;

        wait_cycles(DEBOUNCE_CYCLES + 5);

        check(uut.rst === 1'b1,
              "Reset asserted");

        check(led === 16'd0,
              "LEDs cleared during reset");

        @(negedge clk);
        btnU = 1'b0;

        wait_cycles(DEBOUNCE_CYCLES + 5);

        check(uut.rst === 1'b0,
              "Reset released");

        check(led[13] === 1'b0,
              "System idle after reset");

        check(led[14] === 1'b0,
              "Done cleared after reset");

        // --------------------------------------
        // TEST 10: Restart after reset
        // --------------------------------------

        $display("TEST 10: Restart after reset");

        run_image_test(
            1'b1, 1'b1, 4'd6, 8'h00, 4'd6
        );

        // --------------------------------------
        // TEST 11: Invalid error position 0
        // --------------------------------------

        $display("TEST 11: Invalid position 0");

        run_image_test(
            1'b1, 1'b0, 4'd0, 8'h00, 4'd0
        );

        // --------------------------------------
        // TEST 12-14: Invalid positions 13-15
        // --------------------------------------

        for (p = 13; p <= 15; p = p + 1) begin

            $display("TEST: Invalid position %0d", p);

            run_image_test(
                1'b1, 1'b0, p[3:0], 8'h00, 4'd0
            );

        end

        // --------------------------------------
        // Final test summary
        // --------------------------------------

        $display("====================================");
        $display("HARDWARE INTERFACE TEST RESULTS");
        $display("====================================");
        $display("Total checks : %0d", total_checks);
        $display("Passed       : %0d",
                 total_checks - failures);
        $display("Failed       : %0d", failures);
        $display("Start pulses : %0d", start_count);

        if (failures == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("====================================");

        $finish;

    end

    // ==========================================
    // 12. Global simulation watchdog
    // ==========================================

    initial begin
        #5000000;

        $display("FATAL: Global simulation timeout");

        $finish;
    end

endmodule
