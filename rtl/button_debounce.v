
`timescale 1ns / 1ps

module button_debounce #(
    parameter integer DEBOUNCE_CYCLES = 1000000
)(
    input  wire clk,
    input  wire rst,
    input  wire button_in,

    output reg  button_level,
    output reg  button_pulse
);

    // Counter width calculation
    localparam integer COUNTER_WIDTH =
        (DEBOUNCE_CYCLES <= 1)
        ? 1 : $clog2(DEBOUNCE_CYCLES);

    // Two-stage input synchronizer
    (* ASYNC_REG = "TRUE" *) reg sync_ff1;
    (* ASYNC_REG = "TRUE" *) reg sync_ff2;

    reg [COUNTER_WIDTH-1:0] counter;

    // Synchronize the asynchronous button input
    always @(posedge clk) begin
        if (rst) begin
            sync_ff1 <= 1'b0;
            sync_ff2 <= 1'b0;
        end
        else begin
            sync_ff1 <= button_in;
            sync_ff2 <= sync_ff1;
        end
    end

    // Debounce and generate a rising-edge pulse
    always @(posedge clk) begin
        if (rst) begin
            counter      <= 0;
            button_level <= 1'b0;
            button_pulse <= 1'b0;
        end
        else begin

            // Pulse lasts for one clock cycle
            button_pulse <= 1'b0;

            if (sync_ff2 == button_level) begin
                counter <= 0;
            end
            else begin
                if (counter == DEBOUNCE_CYCLES - 1) begin
                    button_level <= sync_ff2;
                    counter      <= 0;

                    // Generate pulse only on button press
                    if (sync_ff2)
                        button_pulse <= 1'b1;
                end
                else begin
                    counter <= counter + 1'b1;
                end
            end
        end
    end

endmodule
