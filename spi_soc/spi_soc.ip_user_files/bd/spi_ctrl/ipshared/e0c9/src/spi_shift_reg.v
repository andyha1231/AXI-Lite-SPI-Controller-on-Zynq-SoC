/*
 * Module: spi_shift_reg
 * Description:
 *   Shifts transmit data on MOSI and captures receive data from MISO for each SPI frame.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module spi_shift_reg (
    input wire sys_clk,     // System clock
    input wire sys_rst_n,   // Active-low synchronous reset
    input wire fall_en,     // Falling-edge enable
    input wire rise_en,     // Rising-edge enable
    input wire load,        // Capture tx_data into transmit shift register
    input wire [15:0] tx_data, // 16-bit parallel transmit data
    input wire miso,        // Serial data from peripheral
    input wire latch_rx,    // Capture receive shift register into rx_data
    output wire mosi,       // Serial data output
    output reg [15:0] rx_data // 16-bit received data
);

    reg [15:0] tx_shift_reg;
    reg [15:0] rx_shift_reg;

    assign mosi = tx_shift_reg[15]; // Continuously reflects MSB

    always @(posedge sys_clk) begin
        if (!sys_rst_n) begin
            tx_shift_reg <= 16'd0;
            rx_shift_reg <= 16'd0;
            rx_data <= 16'd0;
        end else begin
            // Load takes priority if fall_en is asserted simultaneously
            if (load) begin
                tx_shift_reg <= tx_data;
            end else if (fall_en) begin
                tx_shift_reg <= {tx_shift_reg[14:0], 1'b0};
            end

            if (rise_en) begin
                rx_shift_reg <= {rx_shift_reg[14:0], miso};
            end

            if (latch_rx) begin
                rx_data <= rx_shift_reg;
            end
        end
    end
endmodule