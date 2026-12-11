
`timescale 1ns / 1ps

module controller #(
    parameter [7:0] LAST_PIXEL = 8'd255
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       tx_busy,
    input  wire       rx_valid,

    output reg  [7:0] pixel_addr,
    output wire       tx_start,
    output wire       write_en,
    output wire       busy,
    output reg        done
);

    // FSM state definitions
    localparam IDLE        = 3'b000;
    localparam READ_PIXEL  = 3'b001;
    localparam ENCODE      = 3'b010;
    localparam TX_START    = 3'b011;
    localparam WAIT_RX     = 3'b100;
    localparam DECODE      = 3'b101;
    localparam STORE_PIXEL = 3'b110;
    localparam NEXT_PIXEL  = 3'b111;

    reg [2:0] state;

    // Control output signals
    assign tx_start = (state == TX_START) && !tx_busy;
    assign write_en = (state == STORE_PIXEL);
    assign busy     = (state != IDLE);

    // Sequential FSM logic
    always @(posedge clk) begin

        if (rst) begin
            state      <= IDLE;
            pixel_addr <= 8'd0;
            done       <= 1'b0;
        end

        else begin
            case (state)

                IDLE: begin
                    if (start) begin
                        pixel_addr <= 8'd0;
                        done       <= 1'b0;
                        state      <= READ_PIXEL;
                    end
                end

                READ_PIXEL: begin
                    state <= ENCODE;
                end

                ENCODE: begin
                    state <= TX_START;
                end

                TX_START: begin
                    if (!tx_busy)
                        state <= WAIT_RX;
                end

                WAIT_RX: begin
                    if (rx_valid)
                        state <= DECODE;
                end

                DECODE: begin
                    state <= STORE_PIXEL;
                end

                STORE_PIXEL: begin
                    state <= NEXT_PIXEL;
                end

                NEXT_PIXEL: begin
                    if (pixel_addr == LAST_PIXEL) begin
                        done  <= 1'b1;
                        state <= IDLE;
                    end
                    else begin
                        pixel_addr <= pixel_addr + 8'd1;
                        state      <= READ_PIXEL;
                    end
                end

                default: begin
                    state      <= IDLE;
                    pixel_addr <= 8'd0;
                    done       <= 1'b0;
                end

            endcase
        end
    end

endmodule
