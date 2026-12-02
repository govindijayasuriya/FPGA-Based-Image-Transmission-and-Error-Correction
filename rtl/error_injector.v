`timescale 1ns/1ps

module error_injector (
    input  wire [6:0] codeword,      // 7-bit codeword from the encoder
    input  wire [2:0] error_pos,     // position to flip (1-7), 0 = no error
    input  wire       error_enable,  // 1 = inject error, 0 = pass through
    output wire [6:0] received       // codeword after the "noisy channel"
);

    // error_mask has a 1 only at the bit we want to flip
    reg [6:0] error_mask;

    always @(*) begin

        error_mask = 7'b0000000;

        if (error_enable) begin
            case (error_pos)
                3'd1: error_mask = 7'b0000001;   // position 1 -> codeword[0]
                3'd2: error_mask = 7'b0000010;   // position 2 -> codeword[1]
                3'd3: error_mask = 7'b0000100;   // position 3 -> codeword[2]
                3'd4: error_mask = 7'b0001000;   // position 4 -> codeword[3]
                3'd5: error_mask = 7'b0010000;   // position 5 -> codeword[4]
                3'd6: error_mask = 7'b0100000;   // position 6 -> codeword[5]
                3'd7: error_mask = 7'b1000000;   // position 7 -> codeword[6]
                default: error_mask = 7'b0000000; // position 0 -> no error
            endcase
        end

    end

    // XOR with 1 flips a bit, XOR with 0 keeps it the same
    assign received = codeword ^ error_mask;

endmodule
