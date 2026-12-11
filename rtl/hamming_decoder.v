
module hamming_decoder (
    input  wire [11:0] codeword_in,
    output wire [7:0]  data_out,
    output wire [3:0]  syndrome,
    output wire        error_detected
);

    // Calculate syndrome bits using even parity
    assign syndrome[0] =
        codeword_in[11] ^
        codeword_in[9]  ^
        codeword_in[7]  ^
        codeword_in[5]  ^
        codeword_in[3]  ^
        codeword_in[1];

    assign syndrome[1] =
        codeword_in[10] ^
        codeword_in[9]  ^
        codeword_in[6]  ^
        codeword_in[5]  ^
        codeword_in[2]  ^
        codeword_in[1];

    assign syndrome[2] =
        codeword_in[8] ^
        codeword_in[7]  ^
        codeword_in[6]  ^
        codeword_in[5]  ^
        codeword_in[0];

    assign syndrome[3] =
        codeword_in[4] ^
        codeword_in[3]  ^
        codeword_in[2]  ^
        codeword_in[1]  ^
        codeword_in[0];

    assign error_detected = (syndrome != 4'b0000);

    // Correct only valid single-bit positions 1 to 12
    reg [11:0] corrected;

    always @(*) begin
        corrected = codeword_in;

        if ((syndrome >= 4'd1) && (syndrome <= 4'd12))
            corrected[12 - syndrome] =
                ~codeword_in[12 - syndrome];
    end

    // Extract the eight original data bits
    assign data_out = {
        corrected[9],
        corrected[7],
        corrected[6],
        corrected[5],
        corrected[3],
        corrected[2],
        corrected[1],
        corrected[0]
    };

endmodule
