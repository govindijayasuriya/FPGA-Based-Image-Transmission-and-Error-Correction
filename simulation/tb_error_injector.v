`timescale 1ns/1ps

// Testbench for the symbol error injector (BPSK version)
// Tries every combination:
//   sample_in    : -1, 0, +1
//   symbol_pos   : 0-15
//   error_enable : 0, 1
//   error_pos    : 0-15
// 3 x 16 x 2 x 16 = 1536 cases

module tb_error_injector;

    reg  signed [1:0] sample_in;
    reg         [3:0] symbol_pos;
    reg               error_enable;
    reg         [3:0] error_pos;
    wire signed [1:0] sample_out;

    // Connect testbench to error injector
    error_injector uut (
        .sample_in(sample_in),
        .symbol_pos(symbol_pos),
        .error_enable(error_enable),
        .error_pos(error_pos),
        .sample_out(sample_out)
    );

    reg signed [1:0] expected;
    reg signed [1:0] samples [0:2];
    integer s, sp, e, p;
    integer errors;
    integer cases;
    integer flipped;     // how many cases should invert the sample

    initial begin

        $dumpfile("tb_error_injector.vcd");
        $dumpvars(0, tb_error_injector);

        samples[0] = -2'sd1;
        samples[1] =  2'sd0;
        samples[2] =  2'sd1;

        errors  = 0;
        cases   = 0;
        flipped = 0;

        $display("Symbol Error Injector Test");
        $display("--------------------------");

        for (s = 0; s < 3; s = s + 1) begin
            for (e = 0; e < 2; e = e + 1) begin
                for (p = 0; p < 16; p = p + 1) begin
                    for (sp = 0; sp < 16; sp = sp + 1) begin

                        sample_in    = samples[s];
                        error_enable = e;
                        error_pos    = p;
                        symbol_pos   = sp;
                        #10;

                        // work out what the output should be
                        expected = sample_in;
                        if (error_enable && error_pos >= 1 && error_pos <= 12 &&
                            symbol_pos == error_pos) begin
                            expected = -sample_in;
                            flipped  = flipped + 1;
                        end

                        cases = cases + 1;

                        if (sample_out !== expected) begin
                            $display("FAIL: sample %0d en %b err_pos %0d sym_pos %0d -> got %0d expected %0d",
                                     sample_in, error_enable, error_pos, symbol_pos,
                                     sample_out, expected);
                            errors = errors + 1;
                        end

                    end
                end
            end
        end

        // a few examples to show in the console / report
        $display("Examples (sample, enable, error_pos, symbol_pos -> output):");
        sample_in = 2'sd1;  error_enable = 1; error_pos = 4'd5;  symbol_pos = 4'd5;  #10;
        $display("   %2d  %b  %2d  %2d  ->  %2d   (selected symbol, inverted)", sample_in, error_enable, error_pos, symbol_pos, sample_out);
        sample_in = -2'sd1; error_enable = 1; error_pos = 4'd5;  symbol_pos = 4'd5;  #10;
        $display("   %2d  %b  %2d  %2d  ->  %2d   (selected symbol, inverted)", sample_in, error_enable, error_pos, symbol_pos, sample_out);
        sample_in = 2'sd1;  error_enable = 1; error_pos = 4'd5;  symbol_pos = 4'd6;  #10;
        $display("   %2d  %b  %2d  %2d  ->  %2d   (other symbol, unchanged)", sample_in, error_enable, error_pos, symbol_pos, sample_out);
        sample_in = 2'sd1;  error_enable = 0; error_pos = 4'd5;  symbol_pos = 4'd5;  #10;
        $display("   %2d  %b  %2d  %2d  ->  %2d   (injection disabled)", sample_in, error_enable, error_pos, symbol_pos, sample_out);
        sample_in = 2'sd1;  error_enable = 1; error_pos = 4'd13; symbol_pos = 4'd13; #10;
        $display("   %2d  %b  %2d  %2d  ->  %2d   (invalid position 13, unchanged)", sample_in, error_enable, error_pos, symbol_pos, sample_out);

        $display("--------------------------");
        $display("Cases tested     : %0d", cases);
        $display("Inverted samples : %0d", flipped);
        $display("Failures         : %0d", errors);

        if (errors == 0)
            $display("RESULT: ALL %0d ERROR INJECTOR CASES PASSED", cases);
        else
            $display("RESULT: %0d ERROR INJECTOR CASES FAILED", errors);

        $finish;

    end

endmodule
