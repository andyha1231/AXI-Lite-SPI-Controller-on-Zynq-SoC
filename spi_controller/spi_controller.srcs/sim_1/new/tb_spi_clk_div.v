/*
 * Module: tb_spi_clk_div
 * Description:
 *   Verifies SPI clock-divider pulse generation across reset and enabled operation.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module tb_spi_clk_div();
    reg sys_clk;
    reg sys_rst_n;
    reg [7:0] clk_div;
    reg en;
    wire fall_en;
    wire rise_en;
// Instantiate the device under test.
    spi_clk_div uut (
        .sys_clk(sys_clk), 
        .sys_rst_n(sys_rst_n), 
        .clk_div(clk_div), 
        .en(en), 
        .fall_en(fall_en), 
        .rise_en(rise_en)
    );

    // Generate a 50 MHz clock (20 ns period -> toggle every 10 ns)
    always #10 sys_clk = ~sys_clk;

    initial begin
// Initialize stimulus signals
        clk_div = 8'd4; 
        sys_clk = 0;
        en = 0;

        // Hold reset active for 5 clock cycles
        sys_rst_n = 0;
        repeat(5) @(posedge sys_clk);
        sys_rst_n = 1; 
        
        // Wait 2 clock cycles after releasing reset
        repeat(2) @(posedge sys_clk);
        en = 1; 
        
        // Observe the generated pulses.
        // With clk_div = 4, a half SCLK period is (4+1) = 5 sys_clk cycles.
        // A full SCLK period is 10 sys_clk cycles.
        repeat(30) @(posedge sys_clk);
        
        // Disable the clock divider to verify output suppression
        en = 0; 
        
        // Wait an additional 15 clock cycles to ensure no further pulses are generated
        repeat(15) @(posedge sys_clk);
    end

endmodule