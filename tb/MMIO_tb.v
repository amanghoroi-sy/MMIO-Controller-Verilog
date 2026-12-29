
`timescale 1ns/1ps

module MMIO_tb;

reg clk;
reg reset;
reg [7:0] addr;
reg [7:0] wdata;
reg wr, re;
reg [7:0] switch_in;

wire [7:0] rdata;
wire [7:0] led_out;

integer passed;
integer failed;

MMIO uut (
    .clk(clk),
    .reset(reset),
    .addr(addr),
    .wdata(wdata),
    .wr(wr),
    .re(re),
    .rdata(rdata),
    .switch_in(switch_in),
    .led_out(led_out)
);

// Clock generation: 10 ns period
always #5 clk = ~clk;

// Read checking task
task check_read;
    input [7:0] expected;
    input [7:0] test_num;
    begin
        @(posedge clk);
        #1;
        if (rdata === expected) begin
            $display("PASS: Test %0d | rdata = %h", test_num, rdata);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Test %0d | Expected %h, Got %h",
                     test_num, expected, rdata);
            failed = failed + 1;
        end
    end
endtask

// Write checking task
task check_led;
    input [7:0] expected;
    input [7:0] test_num;
    begin
        #1;
        if (led_out === expected) begin
            $display("PASS: Test %0d | led_out = %h", test_num, led_out);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Test %0d | Expected %h, Got %h",
                     test_num, expected, led_out);
            failed = failed + 1;
        end
    end
endtask

initial begin
    $dumpfile("MMIO.vcd");
    $dumpvars(0, MMIO_tb);

    clk = 0;
    reset = 1;
    addr = 0;
    wdata = 0;
    wr = 0;
    re = 0;
    switch_in = 0;

    passed = 0;
    failed = 0;

    // TEST 1: Asynchronous reset
    #2;
    reset = 0;
    #2;

    if (led_out === 8'h00 && uut.status_reg === 8'h00 &&
        uut.control_reg === 8'h00 && rdata === 8'h00) begin
        $display("PASS: Test 1 | Reset");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: Test 1 | Reset");
        failed = failed + 1;
    end

    @(negedge clk);
    reset = 1;

    // TEST 2: Read switch input
    switch_in = 8'h3C;
    addr = 8'h00;
    re = 1;
    wr = 0;
    check_read(8'h3C, 2);

    // TEST 3: Write LED register
    @(negedge clk);
    re = 0;
    wr = 1;
    addr = 8'h04;
    wdata = 8'hA5;

    @(posedge clk);
    #1;
    wr = 0;
    check_led(8'hA5, 3);

    // TEST 4: Read LED register
    @(negedge clk);
    addr = 8'h04;
    re = 1;
    check_read(8'hA5, 4);

    // TEST 5: Write status register
    @(negedge clk);
    re = 0;
    wr = 1;
    addr = 8'h08;
    wdata = 8'h55;

    @(posedge clk);
    #1;
    wr = 0;

    if (uut.status_reg === 8'h55) begin
        $display("PASS: Test 5 | Status write");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: Test 5 | Status write");
        failed = failed + 1;
    end

    // TEST 6: Read status register
    @(negedge clk);
    addr = 8'h08;
    re = 1;
    check_read(8'h55, 6);

    // TEST 7: Write control register
    @(negedge clk);
    re = 0;
    wr = 1;
    addr = 8'h0C;
    wdata = 8'hF0;

    @(posedge clk);
    #1;
    wr = 0;

    if (uut.control_reg === 8'hF0) begin
        $display("PASS: Test 7 | Control write");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: Test 7 | Control write");
        failed = failed + 1;
    end

    // TEST 8: Read control register
    @(negedge clk);
    addr = 8'h0C;
    re = 1;
    check_read(8'hF0, 8);

    // TEST 9: Invalid address
    @(negedge clk);
    addr = 8'h10;
    re = 1;
    check_read(8'h00, 9);

    // TEST 10: Simultaneous read and write
    @(negedge clk);
    addr = 8'h04;
    wdata = 8'hFF;
    wr = 1;
    re = 1;

    check_read(8'h00, 10);

    #1;
    if (led_out === 8'hA5) begin
        $display("PASS: Test 11 | Simultaneous access ignored");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: Test 11 | LED unexpectedly changed");
        failed = failed + 1;
    end

    // Final results
    @(negedge clk);
    wr = 0;
    re = 0;

    $display("--------------------------------");
    $display("MMIO TEST RESULTS");
    $display("Passed: %0d", passed);
    $display("Failed: %0d", failed);
    $display("--------------------------------");

    if (failed == 0)
        $display("ALL TESTS PASSED!");
    else
        $display("SOME TESTS FAILED!");

    $finish;
end

endmodule
