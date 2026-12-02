module hamming_decoder (
    input  wire [6:0] received,
    output wire [2:0] syndrome,
    output wire       error_detected,
    output reg  [6:0] corrected,
    output wire [3:0] data_out
);

// 1. Syndrome calculation

assign syndrome[0] = received[0] ^
                     received[2] ^
                     received[4] ^
                     received[6];

assign syndrome[1] = received[1] ^
                     received[2] ^
                     received[5] ^
                     received[6];

assign syndrome[2] = received[3] ^
                     received[4] ^
                     received[5] ^
                     received[6];

// 2. Error detection                     

assign error_detected = (syndrome != 3'b000);

// 3. Error correction

always @(*) begin

    corrected = received;

    if (syndrome != 3'b000)
        corrected[syndrome - 1] =
            ~received[syndrome - 1];

end

// 4. Original data extraction

assign data_out[0] = corrected[2];
assign data_out[1] = corrected[4];
assign data_out[2] = corrected[5];
assign data_out[3] = corrected[6];

endmodule