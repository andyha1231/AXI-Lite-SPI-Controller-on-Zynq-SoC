/*
 * Module: tb_spi_fsm
 * Description:
 *   Verifies SPI state-machine sequencing, busy handling, and completion signaling.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module tb_spi_fsm();
    reg sys_clk, sys_rst_n, spi_en, start;
    reg fall_en, rise_en; 
    wire sclk, clk_div_en, load, latch_rx, assert_cs, deassert_cs, busy, done;
    integer i;

    spi_fsm uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .spi_en(spi_en),
        .start(start),
        .fall_en(fall_en),
        .rise_en(rise_en),
        .sclk(sclk),
        .clk_div_en(clk_div_en),
        .load(load),
        .latch_rx(latch_rx),
        .assert_cs(assert_cs),
        .deassert_cs(deassert_cs),
        .busy(busy),
        .done(done)
    );
    
    always #10 sys_clk = ~sys_clk;

    initial begin
        sys_clk = 0; 
        sys_rst_n = 0; 
        spi_en = 0; 
        start = 0;
        fall_en <= 0; 
        rise_en <= 0;

        repeat(5) @(posedge sys_clk); 
        sys_rst_n = 1; 
        
        spi_en = 1; 
        start = 1; 
        @(posedge sys_clk); 
        start = 0; 
        for (i = 0; i < 16; i = i + 1) begin
            repeat(2) @(posedge sys_clk);
            fall_en = 1; 
            @(posedge sys_clk); 
            fall_en = 0;
            
            rise_en = 1; 
            @(posedge sys_clk); 
            rise_en = 0;
            
            // Requirement 4: Assert start while busy is high.
            if (i == 8) begin
                start = 1; 
                @(posedge sys_clk);
                start = 0;
                @(posedge sys_clk); // Complete the 2-cycle gap
            end 
            else begin
                repeat(2) @(posedge sys_clk);
            end
        end
        
        wait(done); 
        
        repeat(5) @(posedge sys_clk);
    end
endmodule