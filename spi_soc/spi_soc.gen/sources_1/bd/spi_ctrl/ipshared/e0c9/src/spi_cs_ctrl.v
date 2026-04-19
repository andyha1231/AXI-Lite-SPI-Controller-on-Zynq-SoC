/*
 * Module: spi_cs_ctrl
 * Description:
 *   Controls the active-low SPI chip select output during each transfer.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module spi_cs_ctrl (
    input wire sys_clk,       // System clock
    input wire sys_rst_n,     // Active-low synchronous reset
    input wire assert_cs,     // Pulse to drive cs_n low
    input wire deassert_cs,   // Pulse to drive cs_n high
    output reg cs_n           // Active-low chip select output
);

    always @(posedge sys_clk) begin
        if (!sys_rst_n) begin
            cs_n <= 1'b1; // Driven to 1 on reset
        end else begin
            if (assert_cs) begin
                cs_n <= 1'b0;
            end else if (deassert_cs) begin
                cs_n <= 1'b1;
            end
        end
    end
endmodule