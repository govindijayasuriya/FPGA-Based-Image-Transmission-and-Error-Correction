`timescale 1ns / 1ps

module hamming_top (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,

    input  wire       error_enable,
    input  wire [3:0] error_pos,
    input  wire       correction_enable,

    input  wire [5:0] read_addr,
    output wire [7:0] read_pixel,

    output wire       busy,
    output wire       done,
    output wire [3:0] syndrome,
    output wire       error_detected
);

    // ==========================================
    // Internal signals
    // ==========================================

    wire [7:0] pixel_addr;
    wire [7:0] pixel_in;

    wire [11:0] codeword;
    wire [11:0] rx_codeword;

    wire [7:0] corrected_pixel;
    wire [7:0] uncorrected_pixel;
    wire [7:0] pixel_out;

    wire tx_start;
    wire tx_busy;
    wire rx_valid;

    wire write_en;
    wire safe_write_en;

    wire rom_valid;
    wire ram_valid;

    // Image-wide transmission settings
    reg       error_enable_reg;
    reg [3:0] error_pos_reg;
    reg       correction_enable_reg;

    // Capture settings when a new image starts.
    // Keep settings unchanged throughout transmission.

    always @(posedge clk) begin
        if (rst) begin
            error_enable_reg      <= 1'b0;
            error_pos_reg         <= 4'd0;
            correction_enable_reg <= 1'b1;
        end
        else if (start && !busy) begin
            error_enable_reg      <= error_enable;
            error_pos_reg         <= error_pos;
            correction_enable_reg <= correction_enable;
        end
    end

    // ==========================================
    // 1. FSM controller
    // ==========================================

    controller #(
        .LAST_PIXEL(8'd63)
    ) controller_inst (
        .clk(clk),
        .rst(rst),
        .start(start),
        .tx_busy(tx_busy),
        .rx_valid(rx_valid),
        .pixel_addr(pixel_addr),
        .tx_start(tx_start),
        .write_en(write_en),
        .busy(busy),
        .done(done)
    );

    // Prevent RAM writes during reset.

    assign safe_write_en = write_en && !rst;

    // ==========================================
    // 2. Original image ROM
    // ==========================================

    image_rom rom_inst (
        .clk(clk),
        .read_enable(1'b1),
        .address(pixel_addr[5:0]),
        .pixel_data(pixel_in),
        .data_valid(rom_valid)
    );

    // ==========================================
    // 3. Hamming (12,8) encoder
    // ==========================================

    hamming_encoder encoder_inst (
        .data_in(pixel_in),
        .codeword(codeword)
    );

    // ==========================================
    // 4. BPSK transceiver
    // ==========================================

    bpsk_transceiver transceiver_inst (
        .clk(clk),
        .rst(rst),
        .start(tx_start),
        .codeword_in(codeword),
        .error_enable(error_enable_reg),
        .error_pos(error_pos_reg),
        .busy(tx_busy),
        .rx_valid(rx_valid),
        .codeword_out(rx_codeword)
    );

    // ==========================================
    // 5. Hamming (12,8) decoder
    // ==========================================

    hamming_decoder decoder_inst (
        .codeword_in(rx_codeword),
        .data_out(corrected_pixel),
        .syndrome(syndrome),
        .error_detected(error_detected)
    );

    // ==========================================
    // 6. Extract data without correction
    // ==========================================

    assign uncorrected_pixel = {
        rx_codeword[9],
        rx_codeword[7],
        rx_codeword[6],
        rx_codeword[5],
        rx_codeword[3],
        rx_codeword[2],
        rx_codeword[1],
        rx_codeword[0]
    };

    // ==========================================
    // 7. Correction selection multiplexer
    // ==========================================

    assign pixel_out = correction_enable_reg
                     ? corrected_pixel
                     : uncorrected_pixel;

    // ==========================================
    // 8. Reconstructed image RAM
    // ==========================================

    image_ram ram_inst (
        .clk(clk),
        .write_enable(safe_write_en),
        .write_address(pixel_addr[5:0]),
        .write_data(pixel_out),
        .read_enable(1'b1),
        .read_address(read_addr),
        .read_data(read_pixel),
        .data_valid(ram_valid)
    );

endmodule
