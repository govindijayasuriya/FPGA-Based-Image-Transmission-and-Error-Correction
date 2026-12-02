module hamming_encoder (
    input  [3:0] data_in,
    output [6:0] codeword
);

    // Parity bits
    wire P1, P2, P4;

    // Calculate parity bits
    assign P1 = data_in[0] ^ data_in[1] ^ data_in[3];
    assign P2 = data_in[0] ^ data_in[2] ^ data_in[3];
    assign P4 = data_in[1] ^ data_in[2] ^ data_in[3];

    // Position:  1   2   3   4   5   6   7
    //           P1  P2  D1  P4  D2  D3  D4

    assign codeword[0] = P1;
    assign codeword[1] = P2;
    assign codeword[2] = data_in[0];
    assign codeword[3] = P4;
    assign codeword[4] = data_in[1];
    assign codeword[5] = data_in[2];
    assign codeword[6] = data_in[3];

endmodule