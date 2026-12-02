`timescale 1ns/1ps

module tb_error_injector;

    reg  [6:0] codeword;
    reg  [2:0] error_pos;
    reg        error_enable;
    wire [6:0] received;

    // Connect testbench to error injector
    error_injector uut (
        .codeword(codeword),
        .error_pos(error_pos),
        .error_enable(error_enable),
        .received(received)
    );

    reg [6:0] expected;
    integer   c, p, e;
    integer   errors;

    // Test codewords (written as codeword[6:0])
    // 1100110 = data 1011 example, plus all 0s, all 1s and one more
    reg [6:0] test_words [0:3];

    initial begin

        $dumpfile("tb_error_injector.vcd");
        $dumpvars(0, tb_error_injector);

        test_words[0] = 7'b1100110;
        test_words[1] = 7'b0000000;
        test_words[2] = 7'b1111111;
        test_words[3] = 7'b0110011;

        errors = 0;

        $display("Error Injector Test");
        $display("-------------------");
        $display("enable pos | codeword  received  expected | result");

        for (c = 0; c < 4; c = c + 1) begin
            for (e = 0; e < 2; e = e + 1) begin
                for (p = 0; p < 8; p = p + 1) begin

                    codeword     = test_words[c];
                    error_enable = e;
                    error_pos    = p;
                    #10;

                    // work out what the output should be
                    expected = codeword;
                    if (error_enable && error_pos != 0)
                        expected[error_pos - 1] = ~codeword[error_pos - 1];

                    if (received === expected)
                        $display("   %b    %0d  | %b   %b   %b  | PASS",
                                 error_enable, error_pos, codeword, received, expected);
                    else begin
                        $display("   %b    %0d  | %b   %b   %b  | FAIL",
                                 error_enable, error_pos, codeword, received, expected);
                        errors = errors + 1;
                    end

                end
            end
        end

        $display("-------------------");
        if (errors == 0)
            $display("All 64 test cases passed.");
        else
            $display("%0d test cases failed.", errors);

        $finish;

    end

endmodule
