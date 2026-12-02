`timescale 1ns/1ps

module tb_encoder;

    reg [3:0] data_in;
    wire [6:0] codeword;

    // Connect testbench to encoder
    hamming_encoder uut (
        .data_in(data_in),
        .codeword(codeword)
    );

    integer i;

    initial begin

        $display("Hamming (7,4) Encoder Test");
        $display("--------------------------");

        // Test all 16 possible inputs
        for (i = 0; i < 16; i = i + 1) begin

            data_in = i;

            #10;

            $display("Input = %b   Codeword = %b",
                     data_in, codeword);

        end

        $display("--------------------------");
        $display("All 16 inputs tested.");

        $finish;
    end

endmodule