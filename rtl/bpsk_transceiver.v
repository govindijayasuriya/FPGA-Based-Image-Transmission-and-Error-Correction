`timescale 1ns/1ps

// BPSK transceiver
// modulator -> wire channel + error injector -> demodulator
//
// Handshake (module_interfaces.md, section 8):
//  - start is accepted only when busy is low
//  - codeword_in, error_enable and error_pos are captured at start
//  - busy is high while the codeword is being sent
//  - rx_valid is high for one clock when codeword_out is ready
//  - codeword_out stays the same until the next transaction or reset
//  - start is ignored while busy is high
//
// Timing: start accepted -> 48 sample clocks -> rx_valid on the 50th clock

module bpsk_transceiver (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,
    input  wire [11:0] codeword_in,
    input  wire        error_enable,
    input  wire [3:0]  error_pos,
    output wire        busy,
    output wire        rx_valid,
    output wire [11:0] codeword_out
);

    localparam IDLE     = 1'b0;
    localparam TRANSMIT = 1'b1;

    reg        state;
    reg        error_enable_reg;   // captured at start
    reg  [3:0] error_pos_reg;      // captured at start
    reg        rx_valid_reg;
    reg [11:0] codeword_out_reg;

    // start only counts when the transceiver is free
    wire accept;
    assign accept = start && (state == IDLE);

    // signals between the blocks
    wire signed [1:0] tx_sample;
    wire signed [1:0] rx_sample;
    wire        [3:0] symbol_pos;
    wire              sample_valid;
    wire       [11:0] demod_codeword;
    wire              demod_done;

    bpsk_modulator modulator_inst (
        .clk(clk),
        .rst(rst),
        .load(accept),
        .codeword_in(codeword_in),
        .sample_out(tx_sample),
        .symbol_pos(symbol_pos),
        .sample_valid(sample_valid)
    );

    bpsk_channel channel_inst (
        .tx_sample(tx_sample),
        .symbol_pos(symbol_pos),
        .error_enable(error_enable_reg),
        .error_pos(error_pos_reg),
        .rx_sample(rx_sample)
    );

    bpsk_demodulator demodulator_inst (
        .clk(clk),
        .rst(rst),
        .clear(accept),
        .sample_valid(sample_valid),
        .sample_in(rx_sample),
        .codeword_out(demod_codeword),
        .codeword_done(demod_done)
    );

    // handshake control
    always @(posedge clk) begin

        rx_valid_reg <= 1'b0;   // rx_valid is only a 1-clock pulse

        if (rst) begin
            state            <= IDLE;
            error_enable_reg <= 1'b0;
            error_pos_reg    <= 4'd0;
            codeword_out_reg <= 12'd0;
        end

        else begin
            case (state)

                IDLE: begin
                    if (start) begin
                        error_enable_reg <= error_enable;
                        error_pos_reg    <= error_pos;
                        state            <= TRANSMIT;
                    end
                end

                TRANSMIT: begin
                    if (demod_done) begin
                        codeword_out_reg <= demod_codeword;
                        rx_valid_reg     <= 1'b1;
                        state            <= IDLE;
                    end
                end

                default: state <= IDLE;

            endcase
        end

    end

    assign busy         = (state == TRANSMIT);
    assign rx_valid     = rx_valid_reg;
    assign codeword_out = codeword_out_reg;

endmodule
