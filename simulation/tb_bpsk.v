`timescale 1ns/1ps

// Testbench for the BPSK transceiver
// (modulator + wire channel + symbol error injector + demodulator)
//
// Test 1 : carrier samples for one codeword (+1,0,-1,0 pattern, MSB first)
// Test 2 : all 4096 codewords, no error
// Test 3 : all 4096 codewords x 12 single-symbol errors
// Test 4 : invalid error positions and disabled injection
// Test 5 : handshake (busy, rx_valid, start while busy, reset)
//
// Needs about 27 ms of sim time (Vivado: "run all").
// The waveform file only records Test 1, otherwise it would be too big.

module tb_bpsk;

    reg         clk;
    reg         rst;
    reg         start;
    reg  [11:0] codeword_in;
    reg         error_enable;
    reg  [3:0]  error_pos;
    wire        busy;
    wire        rx_valid;
    wire [11:0] codeword_out;

    bpsk_transceiver uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .codeword_in(codeword_in),
        .error_enable(error_enable),
        .error_pos(error_pos),
        .busy(busy),
        .rx_valid(rx_valid),
        .codeword_out(codeword_out)
    );

    // 100 MHz clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // ------------------------------------------------------------
    // counters
    // ------------------------------------------------------------
    integer passed;
    integer failed;
    integer test_passed;
    integer test_failed;
    integer rx_valid_count;   // every rx_valid pulse seen

    always @(posedge clk) begin
        if (rx_valid)
            rx_valid_count = rx_valid_count + 1;
    end

    // record the carrier samples of one transmission (for test 1)
    reg              capture_en;
    integer          sample_idx;
    reg signed [1:0] tx_samples [0:47];
    reg signed [1:0] rx_samples [0:47];

    always @(posedge clk) begin
        if (capture_en && uut.sample_valid && sample_idx < 48) begin
            tx_samples[sample_idx] = uut.tx_sample;
            rx_samples[sample_idx] = uut.rx_sample;
            sample_idx = sample_idx + 1;
        end
    end

    // ------------------------------------------------------------
    // tasks
    // ------------------------------------------------------------
    task check;
        input condition;
        input [8*80-1:0] message;
        begin
            if (condition === 1'b1) begin
                passed      = passed + 1;
                test_passed = test_passed + 1;
            end
            else begin
                failed      = failed + 1;
                test_failed = test_failed + 1;
                $display("FAIL: %0s (time %0t)", message, $time);
            end
        end
    endtask

    task start_test;
        begin
            test_passed = 0;
            test_failed = 0;
        end
    endtask

    task end_test;
        input [8*40-1:0] name;
        begin
            if (test_failed == 0)
                $display("%0s : PASS (%0d checks)", name, test_passed);
            else
                $display("%0s : FAIL (%0d passed, %0d failed)", name, test_passed, test_failed);
        end
    endtask

    // send one codeword and wait for rx_valid
    reg     [11:0] result;
    integer        cycles;     // clocks from start to rx_valid
    reg            busy_ok;    // busy stayed high until rx_valid

    task send_codeword;
        input [11:0] cw;
        input        en;
        input [3:0]  pos;
        begin
            @(negedge clk);
            codeword_in  = cw;
            error_enable = en;
            error_pos    = pos;
            start        = 1'b1;

            @(negedge clk);
            start   = 1'b0;
            cycles  = 1;
            busy_ok = busy;

            while (!rx_valid && cycles < 200) begin
                @(negedge clk);
                cycles = cycles + 1;
                if (!rx_valid && !busy)
                    busy_ok = 1'b0;
            end

            result = codeword_out;
        end
    endtask

    // expected codeword after a single symbol error
    // position 1 = codeword[11] (sent first), position 12 = codeword[0]
    function [11:0] add_error;
        input [11:0] cw;
        input        en;
        input [3:0]  pos;
        begin
            if (en && pos >= 1 && pos <= 12)
                add_error = cw ^ (12'b1 << (12 - pos));
            else
                add_error = cw;
        end
    endfunction

    // reference carrier sample for sample number i
    function signed [1:0] ref_carrier;
        input integer i;
        begin
            case (i % 4)
                0:       ref_carrier =  2'sd1;
                2:       ref_carrier = -2'sd1;
                default: ref_carrier =  2'sd0;
            endcase
        end
    endfunction

    // ------------------------------------------------------------
    // main test sequence
    // ------------------------------------------------------------
    integer c, p, i, k;
    integer bit_num;
    integer start_count;
    reg  [11:0] cw_a;
    reg  [11:0] cw_b;
    reg  [11:0] held;
    reg         stable;
    reg  signed [1:0] exp_sample;

    initial begin

        $timeformat(-9, 0, " ns", 10);

        $dumpfile("tb_bpsk.vcd");
        $dumpvars(0, tb_bpsk);

        passed         = 0;
        failed         = 0;
        rx_valid_count = 0;
        capture_en     = 0;
        sample_idx     = 0;

        start        = 1'b0;
        codeword_in  = 12'd0;
        error_enable = 1'b0;
        error_pos    = 4'd0;

        // reset
        rst = 1'b1;
        repeat (3) @(negedge clk);
        rst = 1'b0;

        $display("==================================================");
        $display(" BPSK Transceiver Test");
        $display("==================================================");

        // --------------------------------------------------------
        // Test 1: carrier samples
        // pixel 172 (10101100) -> Hamming(12,8) word 011101001100
        // --------------------------------------------------------
        start_test;

        cw_a = 12'b011101001100;

        // no error: samples must follow the BPSK rule
        sample_idx = 0;
        capture_en = 1;
        send_codeword(cw_a, 1'b0, 4'd0);
        capture_en = 0;

        check(sample_idx == 48, "48 samples per codeword");

        for (i = 0; i < 48; i = i + 1) begin
            bit_num = 11 - (i / 4);
            if (cw_a[bit_num])
                exp_sample = ref_carrier(i);
            else
                exp_sample = -ref_carrier(i);

            check(tx_samples[i] === exp_sample, "modulator sample");
            check(rx_samples[i] === exp_sample, "channel passes sample unchanged");
        end

        check(result === cw_a, "codeword received without error");

        $display("Example: sent %b, received %b (no error)", cw_a, result);

        // error at symbol 6: only samples 20-23 must be inverted
        sample_idx = 0;
        capture_en = 1;
        send_codeword(cw_a, 1'b1, 4'd6);
        capture_en = 0;

        for (i = 0; i < 48; i = i + 1) begin
            if (i / 4 == 5)
                check(rx_samples[i] === -tx_samples[i], "symbol 6 samples inverted");
            else
                check(rx_samples[i] === tx_samples[i], "other symbols unchanged");
        end

        check(result === add_error(cw_a, 1'b1, 4'd6), "bit 6 flipped in received word");

        $display("Example: sent %b, received %b (error at position 6)", cw_a, result);

        end_test("Test 1 - Carrier samples       ");

        $dumpoff;   // stop recording the waveform here

        // --------------------------------------------------------
        // Test 2: every codeword, no error
        // --------------------------------------------------------
        start_test;

        for (c = 0; c < 4096; c = c + 1) begin
            send_codeword(c, 1'b0, 4'd0);
            check(result === c, "no-error transmission");
        end

        end_test("Test 2 - 4096 clean codewords  ");

        // --------------------------------------------------------
        // Test 3: every codeword with every single-symbol error
        // --------------------------------------------------------
        start_test;

        for (c = 0; c < 4096; c = c + 1) begin
            for (p = 1; p <= 12; p = p + 1) begin
                send_codeword(c, 1'b1, p);
                check(result === add_error(c, 1'b1, p), "single-symbol error");
            end
        end

        end_test("Test 3 - 49152 symbol errors   ");

        // --------------------------------------------------------
        // Test 4: invalid positions and disabled injection
        // --------------------------------------------------------
        start_test;

        for (k = 0; k < 16; k = k + 1) begin
            c = (k * 273) % 4096;   // spread of test words

            // enabled but invalid position -> no error
            send_codeword(c, 1'b1, 4'd0);
            check(result === c, "position 0 gives no error");
            for (p = 13; p <= 15; p = p + 1) begin
                send_codeword(c, 1'b1, p);
                check(result === c, "position 13-15 gives no error");
            end

            // disabled -> no error for every position
            for (p = 1; p <= 12; p = p + 1) begin
                send_codeword(c, 1'b0, p);
                check(result === c, "disabled injection gives no error");
            end
        end

        end_test("Test 4 - Invalid / disabled    ");

        // --------------------------------------------------------
        // Test 5: handshake
        // --------------------------------------------------------
        start_test;

        // 5a: timing of busy and rx_valid
        cw_a = 12'hA5C;
        send_codeword(cw_a, 1'b0, 4'd0);
        check(busy_ok === 1'b1, "busy high until rx_valid");
        check(cycles == 50, "rx_valid 50 clocks after start");
        check(busy === 1'b0, "busy low when rx_valid is high");
        check(result === cw_a, "correct codeword");
        @(negedge clk);
        check(rx_valid === 1'b0, "rx_valid is a 1-clock pulse");

        // 5b: codeword_out stays the same after rx_valid
        held   = codeword_out;
        stable = 1'b1;
        codeword_in = 12'h000;       // changing inputs must not matter now
        repeat (30) begin
            @(negedge clk);
            if (codeword_out !== held || rx_valid !== 1'b0)
                stable = 1'b0;
        end
        check(stable === 1'b1, "codeword_out stable after rx_valid");

        // 5c: start while busy is ignored
        cw_a = 12'h3C9;
        cw_b = 12'h6A5;
        start_count = rx_valid_count;

        @(negedge clk);
        codeword_in  = cw_a;
        error_enable = 1'b0;
        error_pos    = 4'd0;
        start        = 1'b1;
        @(negedge clk);
        start        = 1'b0;

        repeat (20) @(negedge clk);
        check(busy === 1'b1, "busy during transmission");
        codeword_in  = cw_b;         // second request while busy
        error_enable = 1'b1;
        error_pos    = 4'd1;
        start        = 1'b1;
        @(negedge clk);
        start        = 1'b0;

        while (!rx_valid) @(negedge clk);
        check(codeword_out === cw_a, "first codeword kept, second start ignored");

        repeat (80) @(negedge clk);
        check(rx_valid_count == start_count + 1, "only one rx_valid for one accepted start");
        check(busy === 1'b0, "transceiver idle after ignored start");

        // 5d: inputs captured at start (changes during transmission ignored)
        cw_a = 12'h5F0;

        @(negedge clk);
        codeword_in  = cw_a;
        error_enable = 1'b1;
        error_pos    = 4'd4;
        start        = 1'b1;
        @(negedge clk);
        start        = 1'b0;

        repeat (10) @(negedge clk);
        codeword_in  = 12'hFFF;
        error_enable = 1'b0;
        error_pos    = 4'd9;

        while (!rx_valid) @(negedge clk);
        check(codeword_out === add_error(cw_a, 1'b1, 4'd4), "codeword and error captured at start");

        // 5e: reset during transmission
        @(negedge clk);
        start_count = rx_valid_count;   // count after the last rx_valid pulse
        codeword_in  = 12'h9B3;
        error_enable = 1'b0;
        error_pos    = 4'd0;
        start        = 1'b1;
        @(negedge clk);
        start        = 1'b0;

        repeat (20) @(negedge clk);
        rst = 1'b1;
        @(negedge clk);
        rst = 1'b0;

        check(busy === 1'b0, "reset clears busy");
        check(rx_valid === 1'b0, "reset clears rx_valid");
        check(codeword_out === 12'd0, "reset clears codeword_out");

        repeat (80) @(negedge clk);
        check(rx_valid_count == start_count, "no rx_valid after reset");

        // 5f: works again after reset
        send_codeword(12'h9B3, 1'b1, 4'd12);
        check(result === add_error(12'h9B3, 1'b1, 4'd12), "transmission after reset");
        check(cycles == 50, "normal timing after reset");

        end_test("Test 5 - Handshake             ");

        // --------------------------------------------------------
        // summary
        // --------------------------------------------------------
        $display("==================================================");
        $display(" Passed checks : %0d", passed);
        $display(" Failed checks : %0d", failed);
        if (failed == 0)
            $display(" RESULT: ALL BPSK TESTS PASSED");
        else
            $display(" RESULT: BPSK TESTS FAILED");
        $display("==================================================");

        $finish;

    end

endmodule
