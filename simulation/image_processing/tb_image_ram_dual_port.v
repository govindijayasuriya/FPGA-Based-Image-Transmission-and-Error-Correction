
`timescale 1ns / 1ps

module tb_image_ram_dual_port;

    reg clk = 0;

    reg write_enable = 0;
    reg [5:0] write_address = 0;
    reg [7:0] write_data = 0;

    reg read_enable = 0;
    reg [5:0] read_address = 0;
    wire [7:0] read_data;
    wire data_valid;

    reg uart_read_enable = 0;
    reg [5:0] uart_read_address = 0;
    wire [7:0] uart_read_data;
    wire uart_data_valid;

    reg [7:0] expected_memory [0:63];

    integer i;
    integer errors = 0;
    integer checks = 0;

    image_ram uut (
        .clk(clk),

        .write_enable(write_enable),
        .write_address(write_address),
        .write_data(write_data),

        .read_enable(read_enable),
        .read_address(read_address),
        .read_data(read_data),
        .data_valid(data_valid),

        .uart_read_enable(uart_read_enable),
        .uart_read_address(uart_read_address),
        .uart_read_data(uart_read_data),
        .uart_data_valid(uart_data_valid)
    );

    always #5 clk = ~clk;

    initial begin

        $display("DUAL READ PORT IMAGE RAM TEST");
        $display("=============================");

        // TEST 1: Write all 64 pixels

        for (i = 0; i < 64; i = i + 1) begin
            expected_memory[i] = (i * 4 + 2) % 256;

            @(negedge clk);
            write_enable = 1;
            write_address = i;
            write_data = expected_memory[i];
        end

        @(negedge clk);
        write_enable = 0;

        $display("TEST 1: All 64 pixels written");

        // TEST 2: Original read port

        for (i = 0; i < 64; i = i + 1) begin
            @(negedge clk);

            read_enable = 1;
            read_address = i;
            uart_read_enable = 0;

            @(posedge clk);
            #1;

            checks = checks + 1;

            if (data_valid !== 1'b1 ||
                read_data !== expected_memory[i] ||
                uart_data_valid !== 1'b0) begin

                errors = errors + 1;
                $display("ERROR: Original port address %0d", i);
            end
        end

        $display("TEST 2: Original port checks completed");

        // TEST 3: UART read port

        for (i = 0; i < 64; i = i + 1) begin
            @(negedge clk);

            read_enable = 0;
            uart_read_enable = 1;
            uart_read_address = i;

            @(posedge clk);
            #1;

            checks = checks + 1;

            if (uart_data_valid !== 1'b1 ||
                uart_read_data !== expected_memory[i] ||
                data_valid !== 1'b0) begin

                errors = errors + 1;
                $display("ERROR: UART port address %0d", i);
            end
        end

        $display("TEST 3: UART port checks completed");

        // TEST 4: Simultaneous independent reads

        for (i = 0; i < 64; i = i + 1) begin
            @(negedge clk);

            read_enable = 1;
            uart_read_enable = 1;

            read_address = i;
            uart_read_address = 63 - i;

            @(posedge clk);
            #1;

            checks = checks + 2;

            if (data_valid !== 1'b1 ||
                read_data !== expected_memory[i]) begin

                errors = errors + 1;
                $display("ERROR: Simultaneous original read %0d", i);
            end

            if (uart_data_valid !== 1'b1 ||
                uart_read_data !== expected_memory[63-i]) begin

                errors = errors + 1;
                $display("ERROR: Simultaneous UART read %0d", 63-i);
            end
        end

        $display("TEST 4: Simultaneous read checks completed");

        // TEST 5: Disable both read ports

        @(negedge clk);

        read_enable = 0;
        uart_read_enable = 0;

        @(posedge clk);
        #1;

        checks = checks + 2;

        if (data_valid !== 1'b0)
            errors = errors + 1;

        if (uart_data_valid !== 1'b0)
            errors = errors + 1;

        $display("TEST 5: Read-disable checks completed");

        // Final results

        $display("=============================");
        $display("Pixels written: 64");
        $display("Total checks: %0d", checks);
        $display("Total errors: %0d", errors);

        if (errors == 0)
            $display("DUAL PORT IMAGE RAM TEST PASSED");
        else
            $fatal(1, "DUAL PORT IMAGE RAM TEST FAILED");

        $finish;
    end

    // Simulation timeout
    initial begin
        #100000;
        $fatal(1, "SIMULATION TIMEOUT");
    end

endmodule
