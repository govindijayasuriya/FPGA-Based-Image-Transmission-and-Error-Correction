module image_ram (
    input wire clk,

    input wire write_enable,
    input wire [5:0] write_address,
    input wire [7:0] write_data,

    input wire read_enable,
    input wire [5:0] read_address,
    output reg [7:0] read_data,
    output reg data_valid,

    input wire uart_read_enable,
    input wire [5:0] uart_read_address,
    output reg [7:0] uart_read_data,
    output reg uart_data_valid
);

    reg [7:0] image_memory [0:63];

    always @(posedge clk) begin
        if (write_enable)
            image_memory[write_address] <= write_data;

        if (read_enable) begin
            read_data <= image_memory[read_address];
            data_valid <= 1'b1;
        end else begin
            data_valid <= 1'b0;
        end

        if (uart_read_enable) begin
            uart_read_data <= image_memory[uart_read_address];
            uart_data_valid <= 1'b1;
        end else begin
            uart_data_valid <= 1'b0;
        end
    end

endmodule