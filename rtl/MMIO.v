module MMIO (
    input wire clk,
    input wire reset,
    input wire [7:0] addr,
    input wire [7:0] wdata,
    input wire wr,
    input wire re,
    output reg [7:0] rdata,
    input wire [7:0] switch_in,
    output reg [7:0] led_out
);

reg [7:0] status_reg;
reg [7:0] control_reg;

always @(posedge clk or negedge reset) begin
    if (!reset) begin
        led_out <= 8'b0;
        status_reg <= 8'b0;
        control_reg <= 8'b0;
    end

    else if (wr & !re) begin
        case (addr)
            8'h04: led_out <= wdata;
            8'h08: status_reg <= wdata;
            8'h0C: control_reg <= wdata; 
        endcase
    end
end
    
always @(posedge clk or negedge reset) begin
    if (!reset) begin
       rdata <= 8'h00; 
    end
    
    else if (re & !wr) begin
        case (addr)
            8'h00: rdata <= switch_in;
            8'h04: rdata <= led_out;
            8'h08: rdata <= status_reg;
            8'h0C: rdata <= control_reg;
            default: rdata <= 8'h00;
        endcase
    end
end
endmodule