
`timescale 1ns / 1ps

module tb_controller_advanced;

    // Controller inputs
    reg clk;
    reg rst;
    reg start;
    reg tx_busy;
    reg rx_valid;

    // Controller outputs
    wire [7:0] pixel_addr;
    wire tx_start;
    wire write_en;
    wire busy;
    wire done;

    // Verification counters
    integer failures;
    integer tests_passed;
    integer tx_count;
    integer write_count;

    // FSM state definitions
    localparam IDLE        = 3'b000;
    localparam TX_START    = 3'b011;
    localparam WAIT_RX     = 3'b100;

    // Test two pixels: addresses 0 and 1
    controller #(
        .LAST_PIXEL(8'd1)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .tx_busy(tx_busy),
        .rx_valid(rx_valid),
        .pixel_addr(pixel_addr),
        .tx_start(tx_start),
        .write_en(write_en),
        .busy(busy),
        .done(done)
    );

    // Generate 100 MHz clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Count transmission and write requests
    always @(posedge clk) begin
        if (rst) begin
            tx_count    <= 0;
            write_count <= 0;
        end
        else begin
            if (tx_start)
                tx_count <= tx_count + 1;

            if (write_en)
                write_count <= write_count + 1;
        end
    end

    // Advance one clock cycle
    task tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    // Check an expected condition
    task check;
        input condition;
        input [8*100-1:0] message;
        begin
            if (condition === 1'b1) begin
                tests_passed = tests_passed + 1;
                $display("PASS: %0s", message);
            end
            else begin
                failures = failures + 1;
                $display("FAIL: %0s", message);
            end
        end
    endtask

    // Reset the controller and mock transceiver
    task reset_system;
        begin
            @(negedge clk);
            rst      = 1'b1;
            start    = 1'b0;
            tx_busy  = 1'b0;
            rx_valid = 1'b0;

            repeat (2) tick;

            @(negedge clk);
            rst = 1'b0;
        end
    endtask

    // Generate a one-cycle start request
    task pulse_start;
        begin
            @(negedge clk);
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;
        end
    endtask

    // Simulate successful reception
    task complete_reception;
        begin
            @(negedge clk);
            tx_busy  = 1'b0;
            rx_valid = 1'b1;

            @(negedge clk);
            rx_valid = 1'b0;
        end
    endtask

    // Simulate a normal pixel transmission
    task process_pixel;
        begin
            wait (tx_start === 1'b1);

            // Allow controller to accept transmission
            tick;

            @(negedge clk);
            tx_busy = 1'b1;

            repeat (48) tick;

            complete_reception;
        end
    endtask

    // Main test sequence
    initial begin

        rst          = 1'b0;
        start        = 1'b0;
        tx_busy      = 1'b0;
        rx_valid     = 1'b0;
        failures     = 0;
        tests_passed = 0;

        $display("====================================");
        $display("ADVANCED FSM CONTROLLER TEST");
        $display("====================================");

        // -----------------------------------------
        // TEST 1: Transceiver already busy
        // -----------------------------------------
        $display("\nTEST 1: Transceiver already busy");

        reset_system;

        @(negedge clk);
        tx_busy = 1'b1;

        pulse_start;

        repeat (10) tick;

        check(dut.state == TX_START,
              "Controller waits in TX_START");

        check(tx_start == 1'b0,
              "No transmission request while tx_busy is high");

        check(tx_count == 0,
              "No transmission accepted while transceiver is busy");

        check(write_count == 0,
              "No premature memory write");

        // Release the busy condition
        @(negedge clk);
        tx_busy = 1'b0;

        #1;

        check(tx_start == 1'b1,
              "Transmission starts when transceiver becomes available");

        tick;

        check(dut.state == WAIT_RX,
              "Controller enters WAIT_RX");

        check(tx_count == 1,
              "Exactly one transmission accepted");

        // -----------------------------------------
        // TEST 2: Delayed reception
        // -----------------------------------------
        $display("\nTEST 2: Delayed reception");

        @(negedge clk);
        tx_busy = 1'b1;

        repeat (80) tick;

        check(dut.state == WAIT_RX,
              "Controller waits for delayed reception");

        check(write_en == 1'b0,
              "No write before reception");

        check(write_count == 0,
              "No pixel stored before rx_valid");

        check(pixel_addr == 8'd0,
              "Pixel address remains unchanged");

        // -----------------------------------------
        // TEST 3: Start request while busy
        // -----------------------------------------
        $display("\nTEST 3: Start request while busy");

        pulse_start;

        repeat (5) tick;

        check(dut.state == WAIT_RX,
              "Additional start does not interrupt reception");

        check(pixel_addr == 8'd0,
              "Additional start does not change pixel address");

        check(tx_count == 1,
              "Additional start does not trigger another transmission");

        // Finish first pixel
        complete_reception;

        // Finish second pixel
        process_pixel;

        wait (done === 1'b1);
        tick;

        check(tx_count == 2,
              "Exactly two transmissions completed");

        check(write_count == 2,
              "Exactly two pixel writes completed");

        check(busy == 1'b0,
              "Controller returns to idle after completion");

        // -----------------------------------------
        // TEST 4: Restart after completion
        // -----------------------------------------
        $display("\nTEST 4: Restart after completion");

        pulse_start;

        check(done == 1'b0,
              "Done clears when a new operation starts");

        check(pixel_addr == 8'd0,
              "New operation starts from pixel zero");

        check(busy == 1'b1,
              "Controller becomes busy again");

        process_pixel;
        process_pixel;

        wait (done === 1'b1);
        tick;

        check(tx_count == 4,
              "Second operation adds two transmissions");

        check(write_count == 4,
              "Second operation adds two pixel writes");

        check(pixel_addr == 8'd1,
              "Second operation finishes at final pixel");

        // -----------------------------------------
        // TEST 5: Reset during transmission
        // -----------------------------------------
        $display("\nTEST 5: Reset during transmission");

        pulse_start;

        // Complete pixel zero
        process_pixel;

        // Begin transmitting pixel one
        wait (tx_start === 1'b1);
        tick;

        @(negedge clk);
        tx_busy = 1'b1;

        repeat (10) tick;

        check(dut.state == WAIT_RX,
              "Controller is waiting for reception before reset");

        check(pixel_addr == 8'd1,
              "Reset test is performed at a nonzero address");

        // Apply reset during transmission
        reset_system;

        check(dut.state == IDLE,
              "Reset returns controller to IDLE");

        check(pixel_addr == 8'd0,
              "Reset clears pixel address");

        check(busy == 1'b0,
              "Reset clears busy");

        check(done == 1'b0,
              "Reset clears done");

        check(tx_start == 1'b0,
              "Reset clears transmission request");

        check(write_en == 1'b0,
              "Reset clears memory write request");

        repeat (5) tick;

        check(write_count == 0,
              "No unexpected writes after reset");

        // Verify normal operation after reset
        pulse_start;

        process_pixel;
        process_pixel;

        wait (done === 1'b1);
        tick;

        check(tx_count == 2,
              "Controller transmits correctly after reset");

        check(write_count == 2,
              "Controller stores correctly after reset");

        check(busy == 1'b0,
              "Controller completes operation after reset");

        // -----------------------------------------
        // Final results
        // -----------------------------------------
        $display("\n====================================");
        $display("ADVANCED FSM TEST SUMMARY");
        $display("====================================");
        $display("Passed checks : %0d", tests_passed);
        $display("Failed checks : %0d", failures);

        if (failures == 0)
            $display("RESULT: ALL ADVANCED TESTS PASSED");
        else
            $display("RESULT: ADVANCED TESTS FAILED");

        $display("====================================");

        $finish;

    end

    // Simulation timeout protection
    initial begin
        #100000;
        $display("FAIL: Advanced simulation timeout");
        $finish;
    end

endmodule
