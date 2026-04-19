/*
 * Module: tb_spi_cs_ctrl
 * Description:
 *   Verifies active-low chip-select assertion and deassertion behavior.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module tb_spi_cs_ctrl();
    reg sys_clk, sys_rst_n, assert_cs, deassert_cs;
    wire cs_n;

    spi_cs_ctrl uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .assert_cs(assert_cs),
        .deassert_cs(deassert_cs),
        .cs_n(cs_n)
    );
    
    always #10 sys_clk = ~sys_clk;

    initial begin
        sys_clk = 0; sys_rst_n = 0; assert_cs = 0; deassert_cs = 0;
        
        repeat(5) @(posedge sys_clk); 
        sys_rst_n = 1; 
        
        repeat(2) @(posedge sys_clk);
        
        assert_cs = 1; 
        @(posedge sys_clk); 
        assert_cs = 0; 
        
        repeat(10) @(posedge sys_clk);
        
        deassert_cs = 1; 
        @(posedge sys_clk); 
        deassert_cs = 0; 
        
        repeat(5) @(posedge sys_clk);
    end
endmodule