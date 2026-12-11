`timescale 1ns / 1ps

module fpga_top #(
    parameter integer DEBOUNCE_CYCLES = 1000000
)(
    input  wire        clk,
    input  wire        btnC,
    input  wire        btnU,
    input  wire [11:0] sw,

    output wire [15:0] led,
    output wire        uart_tx_pin
);

    // ==========================================
    // 1. Reset synchronization and initialization
    // ==========================================

    (* ASYNC_REG = "TRUE" *)
    reg [1:0] reset_sync = 2'b11;

    always @(posedge clk or posedge btnU) begin
        if (btnU)
            reset_sync <= 2'b11;
        else
            reset_sync <= {reset_sync[0], 1'b0};
    end

    wire reset_request;
    assign reset_request = reset_sync[1];

    localparam integer RESET_COUNTER_WIDTH =
        (DEBOUNCE_CYCLES <= 1)
        ? 1 : $clog2(DEBOUNCE_CYCLES);

    reg [RESET_COUNTER_WIDTH-1:0] reset_counter = 0;
    reg rst = 1'b1;

    always @(posedge clk) begin
        if (reset_request) begin
            reset_counter <= 0;
            rst <= 1'b1;
        end
        else if (rst) begin
            if (reset_counter == DEBOUNCE_CYCLES - 1) begin
                reset_counter <= 0;
                rst <= 1'b0;
            end
            else begin
                reset_counter <= reset_counter + 1'b1;
            end
        end
    end

    // ==========================================
    // 2. Start button debouncing
    // ==========================================

    wire start_level;
    wire start_pulse;

    button_debounce #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) start_button_inst (
        .clk(clk),
        .rst(rst),
        .button_in(btnC),
        .button_level(start_level),
        .button_pulse(start_pulse)
    );

    // ==========================================
    // 3. Switch synchronization
    // ==========================================

    (* ASYNC_REG = "TRUE" *)
    reg [11:0] sw_sync1;

    (* ASYNC_REG = "TRUE" *)
    reg [11:0] sw_sync2;

    always @(posedge clk) begin
        if (rst) begin
            sw_sync1 <= 12'd0;
            sw_sync2 <= 12'd0;
        end
        else begin
            sw_sync1 <= sw;
            sw_sync2 <= sw_sync1;
        end
    end

    // ==========================================
    // 4. Switch assignments
    // ==========================================

    wire [5:0] read_addr;
    wire [3:0] error_pos;
    wire error_enable;
    wire correction_enable;

    assign read_addr         = sw_sync2[5:0];
    assign error_pos         = sw_sync2[9:6];
    assign error_enable      = sw_sync2[10];
    assign correction_enable = sw_sync2[11];

    // ==========================================
    // 5. Integrated system signals
    // ==========================================

    wire [7:0] read_pixel;
    wire [3:0] syndrome;

    wire busy;
    wire done;
    wire error_detected;
    wire start;


    // ==========================================
    // 6. UART interface signals
    // ==========================================

    wire uart_read_enable;
    wire [5:0] uart_read_address;
    wire [7:0] uart_read_data;
    wire uart_data_valid;

    wire uart_start;
    wire [7:0] uart_data;
    wire uart_busy;
    wire uart_done;

    wire transfer_done;
    wire transfer_busy;
    reg frame_sent;

// Prevent a new image operation until
// the previous UART transfer is complete.

always @(posedge clk) begin
    if (rst || start)
        frame_sent <= 1'b0;
    else if (transfer_done)
        frame_sent <= 1'b1;
end

assign start = start_pulse &&
               !busy &&
               !rst &&
               !transfer_busy &&
               (!done || frame_sent);

    // ==========================================
    // 7. Hamming image processing system
    // ==========================================

    hamming_top system_inst (
        .clk(clk),
        .rst(rst),
        .start(start),

        .error_enable(error_enable),
        .error_pos(error_pos),
        .correction_enable(correction_enable),

        .read_addr(read_addr),
        .read_pixel(read_pixel),

        .uart_read_enable(uart_read_enable),
        .uart_read_address(uart_read_address),
        .uart_read_data(uart_read_data),
        .uart_data_valid(uart_data_valid),

        .busy(busy),
        .done(done),
        .syndrome(syndrome),
        .error_detected(error_detected)
    );

    // ==========================================
    // 8. Image UART sender
    // ==========================================

    image_uart_sender image_sender_inst (
        .clk(clk),
        .rst(rst),
        .processing_done(done),

        .ram_read_enable(uart_read_enable),
        .ram_read_address(uart_read_address),
        .ram_read_data(uart_read_data),
        .ram_data_valid(uart_data_valid),

        .uart_start(uart_start),
        .uart_data(uart_data),
        .uart_busy(uart_busy),
        .uart_done(uart_done),

        .transfer_done(transfer_done),
        .transfer_busy(transfer_busy)
    );

    // ==========================================
    // 9. UART transmitter
    // ==========================================

    uart_tx #(
        .CLK_FREQ_HZ(100000000),
        .BAUD_RATE(115200)
    ) uart_tx_inst (
        .clk(clk),
        .rst(rst),
        .start(uart_start),
        .data_in(uart_data),
        .tx(uart_tx_pin),
        .busy(uart_busy),
        .done(uart_done)
    );

    // ==========================================
    // 10. LED output assignments
    // ==========================================

    assign led[7:0] = (done && !rst)
                    ? read_pixel : 8'd0;

    assign led[11:8] = (done && !rst)
                     ? syndrome : 4'd0;

    assign led[12] = done && error_detected && !rst;
    assign led[13] = busy && !rst;
    assign led[14] = done && !rst;
    assign led[15] = 1'b0;

endmodule
