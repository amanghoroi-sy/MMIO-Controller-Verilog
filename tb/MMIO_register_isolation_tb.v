
`timescale 1ns/1ps

module MMIO_register_isolation_tb;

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

// Clock generation
always #5 clk = ~clk;

// Read verification task
task check_read;
    input [7:0] expected;
    input integer test_num;
    begin
        @(posedge clk);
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

    $dumpfile("MMIO_ri.vcd");
    $dumpvars(0, MMIO_register_isolation_tb);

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

    // TEST 1: Write LED = AA
    @(negedge clk);
    addr = 8'h04;
    wdata = 8'hAA;
    wr = 1;

    @(posedge clk);
    #1;

    // TEST 2: Write STATUS = BB
    @(negedge clk);
    addr = 8'h08;
    wdata = 8'hBB;

    @(posedge clk);
    #1;

    // TEST 3: Write CONTROL = CC
    @(negedge clk);
    addr = 8'h0C;
    wdata = 8'hCC;

    @(posedge clk);
    #1;

    // TEST 4: Change LED = 11
    @(negedge clk);
    addr = 8'h04;
    wdata = 8'h11;

    @(posedge clk);
    #1;
    wr = 0;

    if (led_out === 8'h11 &&
        uut.status_reg === 8'hBB &&
        uut.control_reg === 8'hCC) begin

        $display("PASS: Test 4 | Register isolation after LED update");
        passed = passed + 1;

    end
    else begin

        $display("FAIL: Test 4 | Register isolation");
        $display("LED = %h, STATUS = %h, CONTROL = %h",
                 led_out, uut.status_reg, uut.control_reg);
        failed = failed + 1;

    end

    // TEST 5: Read LED
    @(negedge clk);
    addr = 8'h04;
    re = 1;
    check_read(8'h11, 5);

    // TEST 6: Read STATUS
    @(negedge clk);
    addr = 8'h08;
    check_read(8'hBB, 6);

    // TEST 7: Read CONTROL
    @(negedge clk);
    addr = 8'h0C;
    check_read(8'hCC, 7);

    @(negedge clk);
    re = 0;

    // Final results
    $display("--------------------------------");
    $display("REGISTER ISOLATION RESULTS");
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
