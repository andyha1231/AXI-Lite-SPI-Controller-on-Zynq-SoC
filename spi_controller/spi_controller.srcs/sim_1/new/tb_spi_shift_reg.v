/*
 * Module: tb_spi_shift_reg
 * Description:
 *   Verifies transmit shifting and receive capture behavior of the SPI shift register.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module tb_spi_shift_reg();
    reg sys_clk, sys_rst_n, fall_en, rise_en, load, miso, latch_rx;
    reg [15:0] tx_data;
    wire mosi;
    wire [15:0] rx_data;

    spi_shift_reg uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .fall_en(fall_en),
        .rise_en(rise_en),
        .load(load),
        .tx_data(tx_data),
        .miso(miso),
        .latch_rx(latch_rx),
        .mosi(mosi),
        .rx_data(rx_data)
    );

    always #10 sys_clk = ~sys_clk;

    initial begin
        sys_clk = 0; 
        sys_rst_n = 0;
        fall_en = 0; 
        rise_en = 0; 
        load = 0; 
        miso = 0; 
        latch_rx = 0; 
        tx_data = 16'd0;
        
        repeat(5) @(posedge sys_clk); 
        sys_rst_n = 1;
        
        tx_data = 16'hA5C3; 
        load = 1; 
        @(posedge sys_clk); 
        load = 0;
        
        repeat(16) begin
            repeat(4) @(posedge sys_clk);
            fall_en = 1; 
            @(posedge sys_clk); 
            fall_en = 0;
        end

        miso = 1;
        repeat(8) begin
            
            repeat(4) @(posedge sys_clk);
            rise_en = 1; 
            @(posedge sys_clk); 
            rise_en = 0;
        end
         miso = 0;
        repeat(8) begin
            
            repeat(4) @(posedge sys_clk);
            rise_en = 1; 
            @(posedge sys_clk); 
            rise_en = 0;
        end
        
        repeat(2) @(posedge sys_clk);
        latch_rx = 1; 
        @(posedge sys_clk); 
        latch_rx = 0; 
        
        repeat(5) @(posedge sys_clk);
    end
endmodule