module image_ram (
    input  wire       clk,

    // Write interface
    input  wire       write_enable,
    input  wire [5:0] write_address,
    input  wire [7:0] write_data,

    // Read interface
    input  wire       read_enable,
    input  wire [5:0] read_address,
    output reg  [7:0] read_data,
    output reg        data_valid
);

    // Memory for 64 reconstructed pixels
    reg [7:0] image_memory [0:63];

    // Synchronous write and read
    always @(posedge clk) begin

        // Write reconstructed pixel
        if (write_enable) begin
            image_memory[write_address] <= write_data;
        end

        // Read stored pixel
        if (read_enable) begin
            read_data <= image_memory[read_address];
            data_valid <= 1'b1;
        end
        else begin
            data_valid <= 1'b0;
        end

    end

endmodule
