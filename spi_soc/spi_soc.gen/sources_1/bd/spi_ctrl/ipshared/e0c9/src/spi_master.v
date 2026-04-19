/*
 * Module: spi_master
 * Description:
 *   Integrates the divider, state machine, chip select controller, and shift register into a complete SPI master.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module spi_master (
    input wire sys_clk,       // 50 MHz clock
    input wire sys_rst_n,     // Active-low synchronous reset
    input wire spi_en,        // SPI controller enable
    input wire [7:0] clk_div, // 8-bit clock divider
    input wire start,         // Initiate transfer pulse
    input wire [15:0] tx_data,// 16-bit transmit data
    input wire miso,          // Serial data input
    output wire cs_n,         // Active-low chip select
    output wire sclk,         // SPI clock output
    output wire mosi,         // Serial data output
    output wire [15:0] rx_data,// 16-bit receive data
    output wire busy,         // Transfer in progress flag
    output wire done          // Completion pulse
);

    wire fall_en, rise_en, clk_div_en, load, latch_rx, assert_cs, deassert_cs; // Internal routes

    spi_clk_div u_clk_div (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .clk_div(clk_div),
        .en(clk_div_en),
        .fall_en(fall_en),
        .rise_en(rise_en)
    );

    spi_shift_reg u_shift_reg (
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

    spi_cs_ctrl u_cs_ctrl (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .assert_cs(assert_cs),
        .deassert_cs(deassert_cs),
        .cs_n(cs_n)
    );

    spi_fsm u_fsm (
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

endmodule