/*
 * Module: tb_spi_controller_v1_0
 * Description:
 *   Provides AXI-Lite verification for the custom SPI controller IP and its SPI datapath integration.
 * Author: Andy Ha
 */

`timescale 1 ns / 1 ps

module tb_spi_controller_v1_0();

localparam AXI_CLK_PERIOD = 20; // 20 ns -> 50 MHz

parameter integer C_S_AXI_DATA_WIDTH    = 32;
parameter integer C_S_AXI_ADDR_WIDTH    = 6;

reg                                 S_AXI_ACLK;
reg                                 S_AXI_ARESETN;
reg [C_S_AXI_ADDR_WIDTH-1:0]        S_AXI_AWADDR;
reg [2:0]                           S_AXI_AWPROT;
reg                                 S_AXI_AWVALID;
wire                                S_AXI_AWREADY;
reg [C_S_AXI_DATA_WIDTH-1:0]        S_AXI_WDATA;
reg [(C_S_AXI_DATA_WIDTH/8)-1:0]    S_AXI_WSTRB;
reg                                 S_AXI_WVALID;
wire                                S_AXI_WREADY;
wire [1:0]                          S_AXI_BRESP;
wire                                S_AXI_BVALID;
reg                                 S_AXI_BREADY;
reg [C_S_AXI_ADDR_WIDTH-1:0]        S_AXI_ARADDR;
reg [2:0]                           S_AXI_ARPROT;
reg                                 S_AXI_ARVALID;
wire                                S_AXI_ARREADY;
wire [C_S_AXI_DATA_WIDTH-1:0]       S_AXI_RDATA;
wire [1:0]                          S_AXI_RRESP;
wire                                S_AXI_RVALID;
reg                                 S_AXI_RREADY;
// SPI interface signals
wire                                sclk;
wire                                cs_n;
wire                                mosi;
reg                                 miso;  // SPI slave model input
// Instantiate the device under test.
spi_controller_v1_0 #(
    .C_S00_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH),
    .C_S00_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH)
) DUT (
    .sclk(sclk),
    .cs_n(cs_n),
    .mosi(mosi),
    .miso(miso),
    
    .s00_axi_aclk(S_AXI_ACLK),
    .s00_axi_aresetn(S_AXI_ARESETN),
    .s00_axi_awaddr(S_AXI_AWADDR),
    .s00_axi_awprot(S_AXI_AWPROT),
    .s00_axi_awvalid(S_AXI_AWVALID),
    .s00_axi_awready(S_AXI_AWREADY),
    .s00_axi_wdata(S_AXI_WDATA),
    .s00_axi_wstrb(S_AXI_WSTRB),
    .s00_axi_wvalid(S_AXI_WVALID),
    .s00_axi_wready(S_AXI_WREADY),
    .s00_axi_bresp(S_AXI_BRESP),
    .s00_axi_bvalid(S_AXI_BVALID),
    .s00_axi_bready(S_AXI_BREADY),
    .s00_axi_araddr(S_AXI_ARADDR),
    .s00_axi_arprot(S_AXI_ARPROT),
    .s00_axi_arvalid(S_AXI_ARVALID),
    .s00_axi_arready(S_AXI_ARREADY),
    .s00_axi_rdata(S_AXI_RDATA),
    .s00_axi_rresp(S_AXI_RRESP),
    .s00_axi_rvalid(S_AXI_RVALID),
    .s00_axi_rready(S_AXI_RREADY)
);
// SPI slave model used to emulate a PMOD ALS response
reg [15:0] spi_slave_data = 16'hABCD;  // Emulated PMOD ALS response data
integer spi_bit_count;
reg [15:0] spi_rx_shift;
reg [31:0] read_data;
// Drive MISO on the falling edge so the master samples stable data on the rising edge.
always @(negedge sclk or posedge cs_n) begin
    if (cs_n) begin
        spi_bit_count <= 0;
        spi_rx_shift <= 0;
        miso <= 1'b0;
    end else begin
        if (spi_bit_count < 16) begin
            miso <= spi_slave_data[15 - spi_bit_count];
            spi_rx_shift <= {spi_rx_shift[14:0], mosi};
            spi_bit_count <= spi_bit_count + 1;
        end
    end
end

initial begin
    S_AXI_ACLK = 1'b0;
    forever #(AXI_CLK_PERIOD / 2) S_AXI_ACLK = ~S_AXI_ACLK;
end

initial begin
    S_AXI_ARESETN = 1'b0;
    repeat (5) @(posedge S_AXI_ACLK);
    S_AXI_ARESETN = 1'b1;
    @(posedge S_AXI_ACLK);
end

initial begin
    S_AXI_AWADDR = 0;
    S_AXI_AWPROT = 0;
    S_AXI_AWVALID = 0;
    S_AXI_WDATA = 0;
    S_AXI_WSTRB = 4'hF;
    S_AXI_WVALID = 0;
    S_AXI_BREADY = 0;
    S_AXI_ARADDR = 0;
    S_AXI_ARPROT = 0;
    S_AXI_ARVALID = 0;
    S_AXI_RREADY = 0;
    miso = 0;

    repeat (10) @(posedge S_AXI_ACLK);

    $display("\n--- Starting Lab 6 Verification Sequence ---\n");

    // Lab Requirement 1: Read FPGA_REV_REG (0x00) -> expect 0x5200_0006
    axi_read(32'h0000_0000, read_data); 
    
    // Lab Requirement 2: Write 0x06 to SPI_CLK_DIV_REG and read back
    axi_write(32'h0000_0018, 32'h0000_0006);
    axi_read(32'h0000_0018, read_data); 

    // Lab Requirement 3: Write 0x0000 to SPI_TX_REG, write 0x03 to SPI_CTRL_REG
    axi_write(32'h0000_0010, 32'h0000_0000); // TX_DATA = 0x0000
    axi_write(32'h0000_0008, 32'h0000_0003); // SPI_EN = 1, START = 1
    
    // Lab Requirement 4: Wait for BUSY to deassert (Polling)
    read_data = 32'h0000_0001; // Force loop condition to start
    while (read_data[0] == 1'b1) begin // While BUSY bit (Bit 0) is 1
        axi_read(32'h0000_000C, read_data); 
        #100; // Wait a few clocks between polls
    end
    
    // Lab Requirement 5: Read SPI_RX_REG -> confirm matches expected frame (0xABCD)
    axi_read(32'h0000_0014, read_data); 
    
    // Lab Requirement 6: Verify writing START without SPI_EN does not initiate transfer
    axi_write(32'h0000_0008, 32'h0000_0000); // SPI_EN = 0
    axi_write(32'h0000_0008, 32'h0000_0001); // START = 1, SPI_EN = 0
    #100;
    axi_read(32'h0000_000C, read_data); // Read status, BUSY should be 0
    
    $display("\n--- Verification Sequence Complete ---\n");
    
    #1000;
    $finish;
end

task axi_write;
    input [31:0] reg_addr;
    input [31:0] reg_data;
begin
    S_AXI_AWPROT = 3'b000;
    S_AXI_WSTRB = 4'hF;
    S_AXI_BREADY = 1'b0;

    @(posedge S_AXI_ACLK);
    S_AXI_AWADDR = reg_addr;
    S_AXI_AWVALID = 1'b1;

    S_AXI_WDATA = reg_data;
    S_AXI_WVALID = 1'b1;
    S_AXI_BREADY = 1;

    while (!(S_AXI_AWREADY && S_AXI_WREADY))
        @(posedge S_AXI_ACLK);

    @(posedge S_AXI_ACLK);
    S_AXI_AWVALID = 1'b0;
    S_AXI_WVALID = 1'b0;

    while (!S_AXI_BVALID)
        @(posedge S_AXI_ACLK);

    @(posedge S_AXI_ACLK);
    S_AXI_BREADY = 1'b0;

    $display ("[%g] AXI_WRITE Addr: 0x%08h | Value: 0x%08h", $time, reg_addr, reg_data);
end
endtask

task axi_read;
    input [31:0] reg_addr;
    output [31:0] reg_value;
begin
    S_AXI_ARPROT = 3'b000;
    S_AXI_RREADY = 1'b0;

    @(posedge S_AXI_ACLK);
    S_AXI_ARADDR = reg_addr;
    S_AXI_ARVALID = 1'b1;

    while (!S_AXI_ARREADY)
        @(posedge S_AXI_ACLK);

    @(posedge S_AXI_ACLK);
    S_AXI_ARVALID = 1'b0;

    S_AXI_RREADY = 1'b1;

    while (!S_AXI_RVALID)
        @(posedge S_AXI_ACLK);
    reg_value = S_AXI_RDATA;

    @(posedge S_AXI_ACLK);
    S_AXI_RREADY = 1'b0;

    $display ("[%g] AXI_READ Addr: 0x%08h | Value: 0x%08h", $time, reg_addr, reg_value);
end
endtask
    
endmodule