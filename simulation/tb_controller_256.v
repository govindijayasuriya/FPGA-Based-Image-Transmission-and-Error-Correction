`timescale 1ns / 1ps

module tb_controller_256;

    reg clk;
    reg rst;
    reg start;
    reg tx_busy;
    reg rx_valid;

    wire [7:0] pixel_addr;
    wire tx_start;
    wire write_en;
    wire busy;
    wire done;

    integer write_count;
    integer tx_count;
    integer failures;
    integer tx_timer;

    // Device Under Test
    controller #(
        .LAST_PIXEL(8'd255)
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

    // Simulated BPSK transceiver
    always @(posedge clk) begin
        if (rst) begin
            tx_busy  <= 1'b0;
            rx_valid <= 1'b0;
            tx_timer <= 0;
        end
        else begin
            rx_valid <= 1'b0;

            if (tx_start && !tx_busy) begin
                tx_busy  <= 1'b1;
                tx_timer <= 48;
            end
            else if (tx_busy) begin
                if (tx_timer == 1) begin
                    tx_busy  <= 1'b0;
                    rx_valid <= 1'b1;
                    tx_timer <= 0;
                end
                else begin
                    tx_timer <= tx_timer - 1;
                end
            end
        end
    end

    // Monitor transmissions and memory writes
    always @(posedge clk) begin
        if (!rst) begin

            if (tx_start && !tx_busy) begin
                if (pixel_addr !== tx_count[7:0]) begin
                    failures = failures + 1;
                    $display("FAIL: Incorrect TX address");
                end

                tx_count = tx_count + 1;

                $display(
                    "TX START: Pixel address = %0d, Time = %0t",
                    pixel_addr, $time
                );
            end

            if (write_en) begin

                if (pixel_addr !== write_count[7:0]) begin
                    failures = failures + 1;

                    $display(
                        "FAIL: Expected address %0d, Received %0d",
                        write_count, pixel_addr
                    );
                end
                else begin
                    $display(
                        "PASS: Pixel %0d write request",
                        pixel_addr
                    );
                end

                if (tx_count != write_count + 1) begin
                    failures = failures + 1;
                    $display("FAIL: Incorrect transmission/write count");
                end

                if (tx_busy) begin
                    failures = failures + 1;
                    $display("FAIL: Write during transmission");
                end

                write_count = write_count + 1;
            end
        end
    end

    // Main test sequence
    initial begin

        $display("====================================");
        $display("FSM CONTROLLER - 256 PIXEL TEST");
        $display("====================================");

        rst         = 1'b1;
        start       = 1'b0;
        write_count = 0;
        tx_count    = 0;
        failures    = 0;

        // Apply reset
        repeat (2) @(negedge clk);
        rst = 1'b0;

        // Verify reset
        if (pixel_addr !== 8'd0 ||
            busy !== 1'b0 ||
            done !== 1'b0) begin

            failures = failures + 1;
            $display("FAIL: Reset condition");
        end
        else begin
            $display("PASS: Reset condition");
        end

        // Start transmission
        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        // Wait for completion
        wait (done === 1'b1);
        @(negedge clk);

        // Verify total memory writes
        if (write_count != 256) begin
            failures = failures + 1;
            $display("FAIL: Incorrect number of writes");
        end

        // Verify total transmissions
        if (tx_count != 256) begin
            failures = failures + 1;
            $display("FAIL: Incorrect number of transmissions");
        end

        // Verify final address
        if (pixel_addr !== 8'd255) begin
            failures = failures + 1;
            $display("FAIL: Incorrect final pixel address");
        end

        // Verify return to IDLE
        if (busy !== 1'b0) begin
            failures = failures + 1;
            $display("FAIL: Controller did not return to IDLE");
        end

        // Verify completion remains asserted
        repeat (3) @(negedge clk);

        if (done !== 1'b1 ||
            write_count != 256 ||
            tx_count != 256) begin

            failures = failures + 1;
            $display("FAIL: Incorrect behavior after completion");
        end

        // Final test report
        $display("====================================");
        $display("Total transmissions : %0d", tx_count);
        $display("Total pixel writes  : %0d", write_count);
        $display("Failures            : %0d", failures);

        if (failures == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("====================================");

        $finish;
    end

    // Simulation timeout protection
    initial begin
        #200000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule

