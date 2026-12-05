
module hamming_encoder (
    input  wire [7:0]  data_in,
    output wire [11:0] codeword
);

    // Data bit mapping
    wire D1 = data_in[7];
    wire D2 = data_in[6];
    wire D3 = data_in[5];
    wire D4 = data_in[4];
    wire D5 = data_in[3];
    wire D6 = data_in[2];
    wire D7 = data_in[1];
    wire D8 = data_in[0];

    // Even parity calculations
    wire P1 = D1 ^ D2 ^ D4 ^ D5 ^ D7;
    wire P2 = D1 ^ D3 ^ D4 ^ D6 ^ D7;
    wire P4 = D2 ^ D3 ^ D4 ^ D8;
    wire P8 = D5 ^ D6 ^ D7 ^ D8;

    // Construct 12-bit codeword
    assign codeword = {
        P1, P2, D1, P4,
        D2, D3, D4, P8,
        D5, D6, D7, D8
    };

endmodule
