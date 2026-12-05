`timescale 1ns/1ps

// Coherent BPSK demodulator
// The receiver knows the same reference carrier (+1, 0, -1, 0).
// For each symbol it multiplies every received sample by the reference
// sample and adds them up (correlation).
//
//    bit 1 : (+1)(+1) + 0 + (-1)(-1) + 0 = +2
//    bit 0 : (-1)(+1) + 0 + (+1)(-1) + 0 = -2
//
// Positive sum -> bit 1, negative sum -> bit 0.
// The 12 decided bits are shifted in (MSB first) to rebuild the codeword.

module bpsk_demodulator (
    input  wire              clk,
    input  wire              rst,
    input  wire              clear,          // clear before a new codeword
    input  wire              sample_valid,   // 1 when sample_in is a real sample
    input  wire signed [1:0] sample_in,
    output reg        [11:0] codeword_out,   // received codeword
    output reg               codeword_done   // 1-clock pulse when 12 bits are received
);

    reg        [1:0] phase;       // sample number inside the symbol (0-3)
    reg        [3:0] bit_count;   // bits received so far (0-11)
    reg signed [3:0] corr;        // correlation sum of the current symbol

    // sign extend the 2-bit sample to 4 bits so the sum does not overflow
    wire signed [3:0] sample_ext;
    assign sample_ext = {{2{sample_in[1]}}, sample_in};

    // correlation after adding this sample
    // reference +1 -> add, reference -1 -> subtract, reference 0 -> nothing
    reg signed [3:0] corr_next;

    always @(*) begin
        case (phase)
            2'd0:    corr_next = corr + sample_ext;
            2'd2:    corr_next = corr - sample_ext;
            default: corr_next = corr;
        endcase
    end

    // bit decision
    wire rx_bit;
    assign rx_bit = (corr_next > 0);

    always @(posedge clk) begin

        codeword_done <= 1'b0;

        if (rst || clear) begin
            phase        <= 2'd0;
            bit_count    <= 4'd0;
            corr         <= 4'sd0;
            codeword_out <= 12'd0;
        end

        else if (sample_valid) begin
            if (phase == 2'd3) begin
                // end of symbol -> decide the bit and shift it in
                codeword_out <= {codeword_out[10:0], rx_bit};
                corr         <= 4'sd0;
                phase        <= 2'd0;

                if (bit_count == 4'd11) begin
                    bit_count     <= 4'd0;
                    codeword_done <= 1'b1;
                end
                else begin
                    bit_count <= bit_count + 4'd1;
                end
            end
            else begin
                corr  <= corr_next;
                phase <= phase + 2'd1;
            end
        end

    end

endmodule
