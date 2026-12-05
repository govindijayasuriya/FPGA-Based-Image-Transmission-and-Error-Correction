`timescale 1ns/1ps

// BPSK modulator
// 1. Loads a 12-bit codeword and sends it one bit at a time (MSB first).
// 2. Every bit becomes one symbol = 4 signed carrier samples.
//
//    reference carrier : +1,  0, -1,  0
//    bit 1             : +1,  0, -1,  0   (same as carrier)
//    bit 0             : -1,  0, +1,  0   (inverted carrier)
//
// One sample is sent every clock, so a codeword takes 12 x 4 = 48 clocks.

module bpsk_modulator (
    input  wire              clk,
    input  wire              rst,
    input  wire              load,          // 1-clock pulse, start sending codeword_in
    input  wire       [11:0] codeword_in,
    output reg  signed [1:0] sample_out,    // carrier sample
    output wire        [3:0] symbol_pos,    // symbol number of this sample (1-12)
    output wire              sample_valid   // 1 while samples are being sent
);

    reg [11:0] shift_reg;   // codeword waiting to be sent, MSB goes out first
    reg  [1:0] phase;       // sample number inside the symbol (0-3)
    reg  [3:0] symbol;      // current symbol (1-12), 0 when not sending
    reg        sending;

    // serializer: move through 4 samples per bit and 12 bits per codeword
    always @(posedge clk) begin

        if (rst) begin
            shift_reg <= 12'd0;
            phase     <= 2'd0;
            symbol    <= 4'd0;
            sending   <= 1'b0;
        end

        else if (load) begin
            shift_reg <= codeword_in;
            phase     <= 2'd0;
            symbol    <= 4'd1;
            sending   <= 1'b1;
        end

        else if (sending) begin
            if (phase == 2'd3) begin
                // last sample of this symbol -> go to the next bit
                phase     <= 2'd0;
                shift_reg <= shift_reg << 1;

                if (symbol == 4'd12) begin
                    // all 12 bits sent
                    symbol  <= 4'd0;
                    sending <= 1'b0;
                end
                else begin
                    symbol <= symbol + 4'd1;
                end
            end
            else begin
                phase <= phase + 2'd1;
            end
        end

    end

    // bit that is being sent now
    wire current_bit;
    assign current_bit = shift_reg[11];

    // carrier generator
    reg signed [1:0] carrier;

    always @(*) begin

        case (phase)
            2'd0:    carrier =  2'sd1;   // +1
            2'd1:    carrier =  2'sd0;   //  0
            2'd2:    carrier = -2'sd1;   // -1
            default: carrier =  2'sd0;   //  0
        endcase

        if (!sending)
            sample_out = 2'sd0;          // channel is quiet when nothing is sent
        else if (current_bit)
            sample_out = carrier;        // bit 1 -> carrier
        else
            sample_out = -carrier;       // bit 0 -> 180 degree phase shift

    end

    assign symbol_pos   = symbol;
    assign sample_valid = sending;

endmodule
