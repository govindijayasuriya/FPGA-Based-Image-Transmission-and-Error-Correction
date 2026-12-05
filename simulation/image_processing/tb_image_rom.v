`timescale 1ns / 1ps

module tb_image_rom;

    reg clk;
    reg read_enable;
    reg [5:0] address;

    wire [7:0] pixel_data;
    wire data_valid;

    // Expected pixel values
    reg [7:0] expected_memory [0:63];

    integer i;
    integer errors;

    // Instantiate Image ROM
    image_rom uut (
        .clk(clk),
        .read_enable(read_enable),
        .address(address),
        .pixel_data(pixel_data),
        .data_valid(data_valid)
    );

    // Generate clock: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        // Load expected pixel values
        $readmemh("image_8x8.mem", expected_memory);

        read_enable = 0;
        address = 0;
        errors = 0;

        // Test all 64 memory locations
        for (i = 0; i < 64; i = i + 1) begin

            @(negedge clk);
            address = i;
            read_enable = 1;

            @(posedge clk);
            #1;

            if (data_valid !== 1'b1) begin
                $display("ERROR: Invalid data at address %0d", i);
                errors = errors + 1;
            end
            else if (pixel_data !== expected_memory[i]) begin
                $display("ERROR at address %0d", i);
                $display("Expected: %h, Received: %h",
                         expected_memory[i], pixel_data);
                errors = errors + 1;
            end
            else begin
                $display("Address %0d: Pixel = %h : PASS",
                         i, pixel_data);
            end

        end

        // Test disabled reading
        @(negedge clk);
        read_enable = 0;

        @(posedge clk);
        #1;

        if (data_valid !== 1'b0) begin
            $display("ERROR: data_valid should be zero");
            errors = errors + 1;
        end

        // Display results
        $display("--------------------------------");
        $display("IMAGE ROM TEST COMPLETED");
        $display("Total pixels tested: 64");
        $display("Errors: %0d", errors);
        $display("--------------------------------");

        if (errors == 0)
            $display("IMAGE ROM TEST PASSED");
        else
            $fatal(1, "IMAGE ROM TEST FAILED");

        $finish;

    end

endmodule
