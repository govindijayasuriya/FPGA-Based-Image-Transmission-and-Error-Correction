`timescale 1ns / 1ps

module tb_uart_tx;

    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [7:0] data_in = 0;

    wire tx;
    wire busy;
    wire done;

    integer bit_count;
    integer errors;

    localparam integer CLKS_PER_BIT = 868;

    uart_tx dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        errors = 0;

        $display("UART TRANSMITTER TEST");
        $display("=====================");

        repeat (5) @(posedge clk);
        rst = 0;

        @(negedge clk);
        data_in = 8'hA5;
        start = 1;

        @(negedge clk);
        start = 0;

        // Check start bit
        repeat (CLKS_PER_BIT / 2) @(posedge clk);

        if (tx !== 1'b0) begin
            $display("ERROR: Start bit incorrect");
            errors = errors + 1;
        end

        // Check 8 data bits, LSB first
        for (bit_count = 0; bit_count < 8; bit_count = bit_count + 1) begin

            repeat (CLKS_PER_BIT) @(posedge clk);

            if (tx !== data_in[bit_count]) begin
                $display("ERROR: Data bit %0d incorrect", bit_count);
                errors = errors + 1;
            end
        end

        // Check stop bit
        repeat (CLKS_PER_BIT) @(posedge clk);

        if (tx !== 1'b1) begin
            $display("ERROR: Stop bit incorrect");
            errors = errors + 1;
        end

        wait(done);

        if (errors == 0)
            $display("PASS: UART transmitted 0xA5 correctly");
        else
            $display("FAIL: %0d errors detected", errors);

        $finish;
    end

endmodule
