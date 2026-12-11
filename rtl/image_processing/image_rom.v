module image_rom (
    input  wire       clk,
    input  wire       read_enable,
    input  wire [5:0] address,
    output reg  [7:0] pixel_data,
    output reg        data_valid
);

    // Memory for 64 grayscale pixels
    reg [7:0] image_memory [0:63];

    // Load hexadecimal pixel data
    initial begin
        $readmemh("image_8x8.mem", image_memory);
    end

    // Read pixel on the rising clock edge
    always @(posedge clk) begin
        if (read_enable) begin
            pixel_data <= image_memory[address];
            data_valid <= 1'b1;
        end
        else begin
            data_valid <= 1'b0;
        end
    end

endmodule
