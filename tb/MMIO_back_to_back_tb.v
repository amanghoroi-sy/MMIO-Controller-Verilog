
`timescale 1ns/1ps

module MMIO_back_to_back_tb;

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

always #5 clk = ~clk;

task check;
    input [7:0] expected;
    input integer test_num;
    begin
        #1;
        if (rdata === expected) begin
            $display("PASS: Test %0d | rdata = %h",
                     test_num, rdata);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: Test %0d | Expected %h, Got %h",
                     test_num, expected, rdata);
            failed = failed + 1;
        end
    end
endtask

initial begin
    $dumpfile("MMIO_btob.vcd");
    $dumpvars(0, MMIO_back_to_back_tb);

    clk = 0;
    reset = 0;
    addr = 0;
    wdata = 0;
    wr = 0;
    re = 0;
    switch_in = 0;

    passed = 0;
    failed = 0;

    // Reset
    #12;
    reset = 1;

    // TEST 1: Write LED
    @(negedge clk);
    addr = 8'h04;
    wdata = 8'hA5;
    wr = 1;

    // TEST 2: Write STATUS immediately
    @(negedge clk);
    addr = 8'h08;
    wdata = 8'h3C;

    // TEST 3: Write CONTROL immediately
    @(negedge clk);
    addr = 8'h0C;
    wdata = 8'hF0;

    @(negedge clk);
    wr = 0;

    // Verify all three writes
    if (led_out === 8'hA5 &&
        uut.status_reg === 8'h3C &&
        uut.control_reg === 8'hF0) begin
        $display("PASS: Tests 1-3 | Back-to-back writes");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: Tests 1-3 | Back-to-back writes");
        failed = failed + 1;
    end

    // TEST 4: Read LED
    addr = 8'h04;
    re = 1;
    @(posedge clk);
    check(8'hA5, 4);

    // TEST 5: Read STATUS immediately
    @(negedge clk);
    addr = 8'h08;
    @(posedge clk);
    check(8'h3C, 5);

    // TEST 6: Read CONTROL immediately
    @(negedge clk);
    addr = 8'h0C;
    @(posedge clk);
    check(8'hF0, 6);

    // TEST 7: Write LED again
    @(negedge clk);
    re = 0;
    wr = 1;
    addr = 8'h04;
    wdata = 8'h55;

    @(posedge clk);
    #1;

    if (led_out === 8'h55) begin
        $display("PASS: Test 7 | LED updated to 55");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: Test 7 | LED update");
        failed = failed + 1;
    end

    // TEST 8: Read LED immediately after write
    @(negedge clk);
    wr = 0;
    re = 1;
    addr = 8'h04;

    @(posedge clk);
    check(8'h55, 8);

    @(negedge clk);
    re = 0;

    $display("--------------------------------");
    $display("BACK-TO-BACK TEST RESULTS");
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
