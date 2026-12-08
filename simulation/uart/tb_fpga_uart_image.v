
`timescale 1ns / 1ps

module tb_fpga_uart_image;

    // ==========================================
    // 1. Simulation configuration
    // ==========================================

    localparam integer DEBOUNCE_CYCLES = 8;
    localparam integer BIT_PERIOD_NS = 8680;

    reg clk = 0;
    reg btnC = 0;
    reg btnU = 0;
    reg [11:0] sw = 0;

    wire [15:0] led;
    wire uart_tx_pin;

    reg [7:0] original_image [0:63];
    reg [7:0] received_packet [0:65];

    integer total_checks = 0;
    integer errors = 0;
    integer start_count = 0;
    integer packet_count = 0;
    integer received_count = 0;
    integer i;

    // ==========================================
    // 2. FPGA top module
    // ==========================================

    fpga_top #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) uut (
        .clk(clk),
        .btnC(btnC),
        .btnU(btnU),
        .sw(sw),
        .led(led),
        .uart_tx_pin(uart_tx_pin)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (uut.start === 1'b1)
            start_count = start_count + 1;
    end

    // ==========================================
    // 3. Automated verification
    // ==========================================

    task check;
        input condition;
        input [8*120-1:0] message;

        begin
            total_checks = total_checks + 1;

            if (condition !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL: %0s at %0t",
                         message, $time);
            end
        end
    endtask

    // ==========================================
    // 4. Clock cycle delay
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
    // 5. Configure FPGA switches
    // ==========================================

    task configure;
        input inject_error;
        input enable_correction;
        input [3:0] error_position;

        begin
            @(negedge clk);

            sw[10] = inject_error;
            sw[11] = enable_correction;
            sw[9:6] = error_position;

            wait_cycles(5);
        end
    endtask

    // ==========================================
    // 6. Start button operation
    // ==========================================

    task press_start;
        begin
            @(negedge clk);
            btnC = 1;

            wait_cycles(DEBOUNCE_CYCLES + 5);

            @(negedge clk);
            btnC = 0;

            wait_cycles(DEBOUNCE_CYCLES + 5);
        end
    endtask

    // ==========================================
    // 7. Receive one actual UART byte
    // ==========================================

    task receive_uart_byte;
        output [7:0] received_byte;

        integer bit_index;

        begin
            // Wait for falling edge of start bit
            @(negedge uart_tx_pin);

            // Sample middle of start bit
            #(BIT_PERIOD_NS / 2);

            check(
                uart_tx_pin === 1'b0,
                "UART start bit"
            );

            // Receive eight bits, LSB first
            for (bit_index = 0;
                 bit_index < 8;
                 bit_index = bit_index + 1) begin

                #(BIT_PERIOD_NS);

                received_byte[bit_index] =
                    uart_tx_pin;
            end

            // Check stop bit
            #(BIT_PERIOD_NS);

            check(
                uart_tx_pin === 1'b1,
                "UART stop bit"
            );
        end
    endtask

    // ==========================================
    // 8. Receive complete 66-byte packet
    // ==========================================

    task receive_packet;
        integer byte_index;
        reg [7:0] received_byte;

        begin
            received_count = 0;

            for (byte_index = 0;
                 byte_index < 66;
                 byte_index = byte_index + 1) begin

                receive_uart_byte(received_byte);

                received_packet[byte_index] =
                    received_byte;

                received_count =
                    received_count + 1;
            end

            packet_count = packet_count + 1;
        end
    endtask

    // ==========================================
    // 9. Verify complete image packet
    // ==========================================

    task verify_packet;
        input [7:0] error_mask;

        integer addr;
        integer matching_pixels;
        reg [7:0] expected_pixel;

        begin
            matching_pixels = 0;

            check(
                received_count == 66,
                "Complete 66-byte packet"
            );

            check(
                received_packet[0] === 8'hAA,
                "First header byte AA"
            );

            check(
                received_packet[1] === 8'h55,
                "Second header byte 55"
            );

            for (addr = 0;
                 addr < 64;
                 addr = addr + 1) begin

                expected_pixel =
                    original_image[addr] ^ error_mask;

                check(
                    received_packet[addr+2]
                    === expected_pixel,
                    "Received pixel matches expected"
                );

                if (received_packet[addr+2]
                    === expected_pixel)

                    matching_pixels =
                        matching_pixels + 1;

                else
                    $display(
                        "Address %0d Expected=%h Received=%h",
                        addr,
                        expected_pixel,
                        received_packet[addr+2]
                    );
            end

            $display(
                "Expected pixel matches: %0d / 64",
                matching_pixels
            );

            $display(
                "Received packet header: %h %h",
                received_packet[0],
                received_packet[1]
            );
        end
    endtask

    // ==========================================
    // 10. Complete image transmission test
    // ==========================================

    task run_image_test;
        input inject_error;
        input enable_correction;
        input [3:0] error_position;
        input [7:0] error_mask;

        integer saved_start_count;

        begin
            configure(
                inject_error,
                enable_correction,
                error_position
            );

            saved_start_count = start_count;

            // Receive UART while FPGA is operating
            fork

                begin
                    receive_packet;
                end

                begin
                    press_start;

                    check(
                        start_count ==
                        saved_start_count + 1,
                        "One accepted start request"
                    );

                    wait(uut.transfer_busy === 1'b1);

                    check(
                        led[14] === 1'b1,
                        "Image processing completed"
                    );

                    // Attempt restart during UART
                    wait_cycles(100);

                    press_start;

                    check(
                        start_count ==
                        saved_start_count + 1,
                        "Restart blocked during UART"
                    );
                end

            join

            verify_packet(error_mask);

            // Wait for UART and sender completion
            wait(uut.transfer_done === 1'b1);

            wait_cycles(5);

            check(
                uut.transfer_busy === 1'b0,
                "UART transfer busy cleared"
            );

            check(
                uut.frame_sent === 1'b1,
                "Frame completion recorded"
            );

            // Check that no additional byte starts
            // while the completed image remains ready.

            repeat (10000) begin
                @(posedge clk);
                #1;

                if (uart_tx_pin !== 1'b1)
                    check(
                        1'b0,
                        "Unexpected extra UART activity"
                    );
            end


            check(
                uart_tx_pin === 1'b1,
                "UART idle after packet"
            );

            $display(
                "Completed packets: %0d",
                packet_count
            );

            $display("--------------------------------");
        end
    endtask

    // ==========================================
    // 11. Main verification sequence
    // ==========================================

    initial begin

        $readmemh(
            "image_8x8.mem",
            original_image
        );

        $display("================================");
        $display("FPGA UART IMAGE INTEGRATION TEST");
        $display("================================");

        for (i = 0; i < 64; i = i + 1) begin
            check(
                (^original_image[i]) !== 1'bx,
                "Reference pixel initialized"
            );
        end

        if (errors != 0)
            $fatal(1, "Reference image unavailable");

        // Reset FPGA
        @(negedge clk);
        btnU = 1;

        wait_cycles(DEBOUNCE_CYCLES + 10);

        @(negedge clk);
        btnU = 0;

        wait_cycles(DEBOUNCE_CYCLES + 10);

        check(
            uart_tx_pin === 1'b1,
            "UART idle after reset"
        );

        // TEST 1: Normal transmission

        $display("TEST 1: Normal image");

        run_image_test(
            1'b0, 1'b1, 4'd0, 8'h00
        );

        // TEST 2: Corrupted transmission

        $display("TEST 2: Corrupted image");

        run_image_test(
            1'b1, 1'b0, 4'd6, 8'h20
        );

        // TEST 3: Corrected transmission

        $display("TEST 3: Corrected image");

        run_image_test(
            1'b1, 1'b1, 4'd6, 8'h00
        );

        // Final verification

        check(
            packet_count == 3,
            "Exactly three packets received"
        );

        check(
            start_count == 3,
            "Exactly three accepted starts"
        );

        $display("================================");
        $display("FINAL UART INTEGRATION RESULTS");
        $display("Packets received: %0d", packet_count);
        $display("Pixel bytes received: %0d",
                 packet_count * 64);
        $display("Total UART bytes: %0d",
                 packet_count * 66);
        $display("Accepted starts: %0d", start_count);
        $display("Total checks: %0d", total_checks);
        $display("Total errors: %0d", errors);

        if (errors == 0)
            $display("FPGA UART IMAGE TEST PASSED");
        else
            $fatal(1, "FPGA UART IMAGE TEST FAILED");

        $display("================================");

        $finish;
    end

    // ==========================================
    // 12. Global simulation watchdog: 30 ms
    // ==========================================

    initial begin
        #30000000;
        $fatal(1, "GLOBAL SIMULATION TIMEOUT");
    end

endmodule
