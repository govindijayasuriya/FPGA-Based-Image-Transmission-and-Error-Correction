`timescale 1ns / 1ps

module tb_image_ram;

    reg clk;

    // Write interface
    reg write_enable;
    reg [5:0] write_address;
    reg [7:0] write_data;

    // Read interface
    reg read_enable;
    reg [5:0] read_address;
    wire [7:0] read_data;
    wire data_valid;

    // Expected pixel values
    reg [7:0] expected_memory [0:63];

    integer i;
    integer errors;

    // Instantiate Image RAM
    image_ram uut (
        .clk(clk),
        .write_enable(write_enable),
        .write_address(write_address),
        .write_data(write_data),
        .read_enable(read_enable),
        .read_address(read_address),
        .read_data(read_data),
        .data_valid(data_valid)
    );

    // Generate clock: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        // Initialize testbench signals
        write_enable = 0;
        write_address = 0;
        write_data = 0;

        read_enable = 0;
        read_address = 0;

        errors = 0;

        // Prepare 64 test pixel values
        for (i = 0; i < 64; i = i + 1) begin
            expected_memory[i] = (i * 4 + 2) % 256;
        end

        // --------------------------------
        // TEST 1: WRITE ALL 64 PIXELS
        // --------------------------------

        $display("STARTING IMAGE RAM WRITE TEST");

        for (i = 0; i < 64; i = i + 1) begin

            @(negedge clk);
            write_enable = 1;
            write_address = i;
            write_data = expected_memory[i];

            @(posedge clk);
            #1;

            $display("Address %0d: Written Pixel = %h",
                     i, write_data);

        end

        @(negedge clk);
        write_enable = 0;

        // --------------------------------
        // TEST 2: READ ALL 64 PIXELS
        // --------------------------------

        $display("STARTING IMAGE RAM READ TEST");

        for (i = 0; i < 64; i = i + 1) begin

            @(negedge clk);
            read_enable = 1;
            read_address = i;

            @(posedge clk);
            #1;

            if (data_valid !== 1'b1) begin
                $display("ERROR: Invalid data at address %0d", i);
                errors = errors + 1;
            end
            else if (read_data !== expected_memory[i]) begin
                $display("ERROR at address %0d", i);
                $display("Expected: %h, Received: %h",
                         expected_memory[i], read_data);
                errors = errors + 1;
            end
            else begin
                $display("Address %0d: Pixel = %h : PASS",
                         i, read_data);
            end

        end

        // --------------------------------
        // TEST 3: DISABLE READING
        // --------------------------------

        @(negedge clk);
        read_enable = 0;

        @(posedge clk);
        #1;

        if (data_valid !== 1'b0) begin
            $display("ERROR: data_valid should be zero");
            errors = errors + 1;
        end

        // --------------------------------
        // DISPLAY FINAL RESULTS
        // --------------------------------

        $display("--------------------------------");
        $display("IMAGE RAM TEST COMPLETED");
        $display("Total pixels written: 64");
        $display("Total pixels read: 64");
        $display("Errors: %0d", errors);
        $display("--------------------------------");

        if (errors == 0)
            $display("IMAGE RAM TEST PASSED");
        else
            $fatal(1, "IMAGE RAM TEST FAILED");

        $finish;

    end

endmodule
