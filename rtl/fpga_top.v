
`timescale 1ns / 1ps

module fpga_top #(
    parameter integer DEBOUNCE_CYCLES = 1000000
)(
    input  wire        clk,
    input  wire        btnC,
    input  wire        btnU,
    input  wire [11:0] sw,

    output wire [15:0] led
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

    // Hold reset until the reset button has
    // remained released for the debounce period.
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

    assign start = start_pulse && !busy && !rst;

    // ==========================================
    // 6. Integrated image transmission system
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

        .busy(busy),
        .done(done),
        .syndrome(syndrome),
        .error_detected(error_detected)
    );

    // ==========================================
    // 7. LED output assignments
    // ==========================================

    // Display reconstructed pixels only after
    // the complete image transmission finishes.

    assign led[7:0] = (done && !rst)
                    ? read_pixel : 8'd0;

    // Display final received codeword syndrome.
    assign led[11:8] = (done && !rst)
                     ? syndrome : 4'd0;

    // Final received codeword error status.
    assign led[12] = done && error_detected && !rst;

    // Transmission in progress.
    assign led[13] = busy && !rst;

    // Image transmission completed.
    assign led[14] = done && !rst;

    // Reserved for future image-wide error status.
    assign led[15] = 1'b0;

endmodule
