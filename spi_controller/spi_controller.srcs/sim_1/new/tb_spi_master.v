/*
 * Module: tb_spi_master
 * Description:
 *   Verifies end-to-end SPI master transfers with a simple SPI slave model.
 * Author: Andy Ha
 */

`timescale 1ns / 1ps

module tb_spi_master();
    reg sys_clk;
    reg sys_rst_n;
    reg spi_en;
    reg [7:0] clk_div;
    reg start;
    reg [15:0] tx_data;
    reg miso;
    
    wire cs_n;
    wire sclk;
    wire mosi;
    wire [15:0] rx_data;
    wire busy;
    wire done;
// Instantiate the top-level SPI master.
    spi_master uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .spi_en(spi_en),
        .clk_div(clk_div),
        .start(start),
        .tx_data(tx_data),
        .miso(miso),
        .cs_n(cs_n),
        .sclk(sclk),
        .mosi(mosi),
        .rx_data(rx_data),
        .busy(busy),
        .done(done)
    );

    // 50 MHz System Clock Generation (20ns period)
    always #10 sys_clk = ~sys_clk;

    // -------------------------------------------------------------------------
// Simple SPI slave model used to drive the MISO line.
    // SPI Mode 3: Data is driven on SCLK falling edge, sampled on rising edge.
    // -------------------------------------------------------------------------
    reg [15:0] slave_tx_data;
    integer slave_bit_idx;

    always @(negedge sclk or posedge cs_n) begin
        if (cs_n) begin
            // When idle, reset the bit index to the MSB
            slave_bit_idx = 15;
            miso = 1'b0; 
        end else begin
            // On the SCLK falling edge, output the current bit.
            miso = slave_tx_data[slave_bit_idx];
            
            // Then decrement the index so the next falling edge gets the next bit.
            if (slave_bit_idx > 0) begin
                slave_bit_idx = slave_bit_idx - 1;
            end
        end
    end

    // -------------------------------------------------------------------------
// Main test stimulus
    // -------------------------------------------------------------------------
    initial begin
// Initialize stimulus signals
        sys_clk = 0; 
        sys_rst_n = 0; 
        spi_en = 0; 
        start = 0; 
        clk_div = 8'd2; 
        tx_data = 16'd0;
        slave_tx_data = 16'd0;
        
        // --- Requirement 1: Reset Behavior ---
        repeat(5) @(posedge sys_clk); 
        sys_rst_n = 1;

        // --- Requirement 2 & 3: Normal Transfer & Specific RX Pattern ---
        spi_en = 1; 
        clk_div = 5'd2;
        tx_data = 16'hA5C3; // Requirement 2 TX data
        slave_tx_data = 16'b000_1100_1010_0000_0; // Requirement 3 RX pattern (ADC reading 0xCA)
        
        start = 1; 
        @(posedge sys_clk); 
        start = 0; 
        
        // Wait for the transfer to complete
        wait(done); 
        @(posedge sys_clk); // Allow 1 clock cycle for the latch_rx to register into rx_data
        
        // --- Requirement 5: Idle Period between transfers ---
        // Verify sclk=1 and cs_n=1 during this period in simulation waveforms
        repeat(20) @(posedge sys_clk); // > 5 cycles
        
        // --- Requirement 4: Assert start while busy is high ---
        tx_data = 16'hf0f0;
        
        // Initiate the second back-to-back transfer
        start = 1; 
        @(posedge sys_clk); 
        start = 0; 
        
        // Wait several clock cycles to get to the middle of the transfer
        repeat(20) @(posedge sys_clk); 
        
        // Fire a rogue start pulse while busy == 1
        start = 1; 
        @(posedge sys_clk); 
        start = 0;
        
        // Ensure the transfer still completes normally despite the interruption
        wait(done); 
        @(posedge sys_clk);
        
        // Wait another idle period
        repeat(10) @(posedge sys_clk);
        
        // --- Requirement 6: Deassert spi_en ---
        spi_en = 0; 
        start = 1; 
        @(posedge sys_clk); 
        start = 0; 
        
        // Wait to verify that no transfer begins (busy stays 0, cs_n stays 1)
        repeat(20) @(posedge sys_clk);
    end
endmodule