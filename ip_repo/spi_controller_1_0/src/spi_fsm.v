/*
 * Module: spi_fsm
 * Description:
 *   Implements the SPI transfer state machine for command, timing, and status control.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module spi_fsm (
    input wire sys_clk,       // System clock
    input wire sys_rst_n,     // Active-low synchronous reset
    input wire spi_en,        // SPI controller enable
    input wire start,         // Request new transfer
    input wire fall_en,       // Falling-edge enable
    input wire rise_en,       // Rising-edge enable
    output reg sclk,          // Registered SCLK output
    output reg clk_div_en,    // Enables the spi_clk_div
    output reg load,          // Asserts to load tx_data
    output reg latch_rx,      // Asserts to capture receive data
    output reg assert_cs,     // Drives cs_n low
    output reg deassert_cs,   // Drives cs_n high
    output reg busy,          // High throughout transfer
    output reg done           // Asserts on transfer completion
);

    localparam IDLE = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam DONE = 2'b10;

    reg [1:0] state;
    reg [4:0] bit_cnt;

    always @(posedge sys_clk) begin
        if (!sys_rst_n) begin
            state <= IDLE;
            sclk <= 1'b1;      // Idle high for Mode 3
            clk_div_en <= 1'b0;
            load <= 1'b0;
            latch_rx <= 1'b0;
            assert_cs <= 1'b0;
            deassert_cs <= 1'b0;
            busy <= 1'b0;
            done <= 1'b0;
            bit_cnt <= 5'd0;
        end else begin
            // Default single-cycle pulse outputs to 0
            load <= 1'b0;
            latch_rx <= 1'b0;
            assert_cs <= 1'b0;
            deassert_cs <= 1'b0;
            done <= 1'b0;

            case (state)
                IDLE: begin
                    sclk <= 1'b1;
                    clk_div_en <= 1'b0;
                    busy <= 1'b0;
                    bit_cnt <= 5'd0;
                    if (start && spi_en) begin
                        load <= 1'b1;
                        assert_cs <= 1'b1;
                        state <= TRANSFER; // Transitions next clock cycle
                    end
                end
                TRANSFER: begin
                    clk_div_en <= 1'b1;
                    busy <= 1'b1;
                    
                    if (fall_en) sclk <= 1'b0; // Driven to 0 on fall_en
                    
                    if (rise_en) begin
                        sclk <= 1'b1; // Back to 1 on rise_en
                        bit_cnt <= bit_cnt + 1'b1; // Increment bit counter
                    end

                    if (bit_cnt == 5'd16) begin
                        latch_rx <= 1'b1;
                        state <= DONE; // Transitions to DONE
                        bit_cnt <= 5'd0;
                    end
                end
                DONE: begin
                    done <= 1'b1;
                    deassert_cs <= 1'b1;
                    clk_div_en <= 1'b0;
                    sclk <= 1'b1;
                    busy <= 1'b0;
                    state <= IDLE; // Transitions back to IDLE
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule