/*
 * Module: spi_clk_div
 * Description:
 *   Generates single-cycle rising-edge and falling-edge enable pulses for the SPI clock divider.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module spi_clk_div (
    input wire sys_clk,     // System clock sourced from 50 MHz PS clock
    input wire sys_rst_n,   // Active-low synchronous reset
    input wire [7:0] clk_div, // 8-bit clock divider value
    input wire en,          // Clock divider enable
    output reg fall_en,     // Single-cycle pulse for SCLK falling edge
    output reg rise_en      // Single-cycle pulse for SCLK rising edge
);

    reg [7:0] counter;
    reg phase; // 0 for high phase, 1 for low phase

    always @(posedge sys_clk) begin
        if (!sys_rst_n) begin
            counter <= 8'd0;
            phase <= 1'b0;
            fall_en <= 1'b0;
            rise_en <= 1'b0;
        end 
        else
            if (en) begin
                fall_en <= 1'b0;
                rise_en <= 1'b0;
                if (counter == clk_div) begin
                    counter <= 8'd0;
                    if (phase == 1'b0) begin
                        fall_en <= 1'b1;
                        phase <= 1'b1;
                    end else begin
                        rise_en <= 1'b1;
                        phase <= 1'b0;
                    end
                end 
                else begin
                    counter <= counter + 1'b1;
                end
            end 
            else begin
                counter <= 8'd0;
                phase <= 1'b0;
                fall_en <= 1'b0;
                rise_en <= 1'b0;
            end
    end
endmodule