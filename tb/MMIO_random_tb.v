
`timescale 1ns/1ps

module MMIO_random_tb;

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
integer i;

// Reference model
reg [7:0] model_led;
reg [7:0] model_status;
reg [7:0] model_control;
reg [7:0] expected_rdata;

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

initial begin

    $dumpfile("MMIO_random.vcd");
    $dumpvars(0, MMIO_random_tb);

    clk = 0;
    reset = 0;
    addr = 0;
    wdata = 0;
    wr = 0;
    re = 0;
    switch_in = 0;

    model_led = 0;
    model_status = 0;
    model_control = 0;
    expected_rdata = 0;

    passed = 0;
    failed = 0;

    // Reset
    #12;
    reset = 1;

    // Run 200 random transactions
    for (i = 0; i < 200; i = i + 1) begin

        @(negedge clk);

        // Random transaction inputs
        addr = $random % 16;
        wdata = $random;
        switch_in = $random;

        wr = $random % 2;
        re = $random % 2;

        // Update reference model based on the transaction
        if (wr && !re) begin
            case (addr)
                8'h04: model_led = wdata;
                8'h08: model_status = wdata;
                8'h0C: model_control = wdata;
            endcase
        end

        if (re && !wr) begin
            case (addr)
                8'h00: expected_rdata = switch_in;
                8'h04: expected_rdata = model_led;
                8'h08: expected_rdata = model_status;
                8'h0C: expected_rdata = model_control;
                default: expected_rdata = 8'h00;
            endcase
        end

        @(posedge clk);
        #1;

        // Compare DUT outputs against reference model
        if (led_out === model_led &&
            uut.status_reg === model_status &&
            uut.control_reg === model_control &&
            rdata === expected_rdata) begin

            passed = passed + 1;

        end
        else begin

            failed = failed + 1;

            $display("FAIL: Transaction %0d", i);
            $display("Address = %h, WDATA = %h, WR = %b, RE = %b",
                     addr, wdata, wr, re);

            $display("LED: Expected %h, Got %h",
                     model_led, led_out);

            $display("STATUS: Expected %h, Got %h",
                     model_status, uut.status_reg);

            $display("CONTROL: Expected %h, Got %h",
                     model_control, uut.control_reg);

            $display("RDATA: Expected %h, Got %h",
                     expected_rdata, rdata);

        end

    end

    @(negedge clk);
    wr = 0;
    re = 0;

    $display("--------------------------------");
    $display("RANDOMISED MMIO TEST RESULTS");
    $display("Total transactions: 200");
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
