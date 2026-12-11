`timescale 1ns / 1ps

module image_uart_sender (
    input wire clk,
    input wire rst,
    input wire processing_done,

    output wire ram_read_enable,
    output reg [5:0] ram_read_address,
    input wire [7:0] ram_read_data,
    input wire ram_data_valid,

    output reg uart_start,
    output reg [7:0] uart_data,
    input wire uart_busy,
    input wire uart_done,

    output reg transfer_done,
    output reg transfer_busy
);

    localparam IDLE       = 4'd0;
    localparam HEADER1    = 4'd1;
    localparam WAIT_H1    = 4'd2;
    localparam HEADER2    = 4'd3;
    localparam WAIT_H2    = 4'd4;
    localparam READ_REQ   = 4'd5;
    localparam WAIT_RAM   = 4'd6;
    localparam SEND_PIXEL = 4'd7;
    localparam WAIT_PIXEL = 4'd8;
    localparam FINISH     = 4'd9;
    localparam WAIT_CLEAR = 4'd10;

    reg [3:0] state;
    reg [7:0] pixel_buffer;

    assign ram_read_enable = (state == READ_REQ);

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            ram_read_address <= 0;
            uart_start <= 0;
            uart_data <= 0;
            pixel_buffer <= 0;
            transfer_done <= 0;
            transfer_busy <= 0;
        end else begin
            uart_start <= 0;
            transfer_done <= 0;

            case (state)

                IDLE: begin
                    transfer_busy <= 0;
                    if (processing_done) begin
                        transfer_busy <= 1;
                        ram_read_address <= 0;
                        state <= HEADER1;
                    end
                end

                HEADER1: begin
                    if (!uart_busy) begin
                        uart_data <= 8'hAA;
                        uart_start <= 1;
                        state <= WAIT_H1;
                    end
                end

                WAIT_H1: begin
                    if (uart_done)
                        state <= HEADER2;
                end

                HEADER2: begin
                    if (!uart_busy) begin
                        uart_data <= 8'h55;
                        uart_start <= 1;
                        state <= WAIT_H2;
                    end
                end

                WAIT_H2: begin
                    if (uart_done)
                        state <= READ_REQ;
                end

                READ_REQ: begin
                    state <= WAIT_RAM;
                end

                WAIT_RAM: begin
                    if (ram_data_valid) begin
                        pixel_buffer <= ram_read_data;
                        state <= SEND_PIXEL;
                    end
                end

                SEND_PIXEL: begin
                    if (!uart_busy) begin
                        uart_data <= pixel_buffer;
                        uart_start <= 1;
                        state <= WAIT_PIXEL;
                    end
                end

                WAIT_PIXEL: begin
                    if (uart_done) begin
                        if (ram_read_address == 6'd63)
                            state <= FINISH;
                        else begin
                            ram_read_address <= ram_read_address + 1'b1;
                            state <= READ_REQ;
                        end
                    end
                end

                FINISH: begin
                    transfer_busy <= 0;
                    transfer_done <= 1;
                    state <= WAIT_CLEAR;
                end

                WAIT_CLEAR: begin
                    if (!processing_done)
                        state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
