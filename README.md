# AXI-Lite SPI Sensor Controller on Zynq SoC

## Overview
This project implements a custom AXI-Lite SPI controller integrated into a Zynq-based SoC on the Zybo Z7. The design connects the Processing System (PS) to custom SPI hardware in the Programmable Logic (PL), then uses a Vitis C application to control the peripheral and read ambient light data from the Digilent PMOD ALS sensor.

The project demonstrates a complete hardware/software flow:

- custom SPI hardware design in Verilog
- AXI-Lite register integration and IP packaging in Vivado
- SoC integration with the Zynq PS
- AXI-Lite and SPI verification through simulation
- embedded software control and runtime verification through a serial terminal interface

## Author
Andy Ha

## Project Objectives
The goals of this project are to:

- build a reusable SPI master subsystem in Verilog
- package the SPI design as a custom AXI-Lite peripheral IP
- expose software-accessible control and status registers
- integrate the peripheral into a Zybo Z7 SoC design
- read sensor data from the PMOD ALS through SPI
- verify the design through simulation and an interactive embedded application

## Repository Contents
This submission is organized into four main folders:

### `spi_soc/`
Vivado SoC project containing the integrated Zynq system, block design, exported hardware platform, and the SPI controller IP connected through AXI.

### `ip_repo/`
Packaged custom AXI IP repository for the SPI controller, including the AXI register interface and testbench used to verify memory-mapped behavior and SPI transfer operation.

### `spi_controller/`
Standalone SPI controller design workspace containing the core Verilog modules and module-level testbenches used during development and verification.

### `output_screenshots/`
Captured project screenshots, including simulation waveforms, block-design documentation, and serial terminal output from the embedded application.

## Hardware Design Summary
The SPI controller hardware is composed of the following main modules:

- `spi_master`: top-level SPI datapath and control integration
- `spi_fsm`: manages transfer sequencing, busy control, and done signaling
- `spi_clk_div`: generates the SPI timing enables from the 50 MHz system clock
- `spi_shift_reg`: shifts transmit data and captures receive data
- `spi_cs_ctrl`: drives the active-low chip select signal
- `spi_controller_v1_0_S00_AXI`: implements the AXI-Lite register interface for software control

The peripheral is memory-mapped at base address `0x43C0_0000` and includes the following software-visible registers:

- `FPGA_REV_REG`
- `SW_RST_REG`
- `SPI_CTRL_REG`
- `SPI_STATUS_REG`
- `SPI_TX_REG`
- `SPI_RX_REG`
- `SPI_CLK_DIV_REG`

## Software Application Summary
The Vitis application provides a serial-terminal menu for interacting with the SPI controller in hardware. The application supports:

- single SPI read transactions
- enable and disable control for the SPI peripheral
- full register inspection
- programmable SPI clock divider updates
- 16-sample sensor capture with min/average/max reporting
- software reset control

The program also extracts the 8-bit PMOD ALS result from the received 16-bit SPI frame using the required bit-field operation:

```c
light_level = (raw_rx >> 5) & 0xFF;
```

## Verification Approach
Verification was performed at multiple levels:

### 1. Module-Level Verification
Individual testbenches were created for the SPI building blocks to verify timing, control behavior, shifting, and chip-select sequencing.

### 2. AXI-Lite Peripheral Verification
An AXI-Lite testbench was used to verify:

- register reads and writes
- clock divider programming
- SPI transfer start behavior
- status register behavior during active transfers
- receive data capture from a known MISO pattern
- blocked transfer behavior when `SPI_EN = 0`

### 3. Hardware/Software Verification
The final design was exercised on hardware using the Vitis serial terminal to confirm:

- correct register access from software
- successful sensor reads through the PMOD ALS
- correct light-level extraction
- stable repeated sampling behavior

## Results
The following screenshots document the implemented hardware design, module-level verification, and embedded software execution.

### Vivado Block Design
![Vivado Block Design](output_screenshots/block_design.png)

### Serial Terminal Output
![Serial Terminal Output 1](output_screenshots/c_app_output_0.png)
![Serial Terminal Output 2](output_screenshots/c_app_output_1.png)

### Simulation Waveforms
The following waveforms document the verification of the core SPI building blocks used in the final SoC design.

### AXI-Lite SPI Controller Integration
![AXI-Lite SPI Controller Waveform](output_screenshots/tb_spi_controller_v1_0_waveform.png)

### SPI Clock Divider
![SPI Clock Divider Waveform](output_screenshots/tb_spi_clk_div_waveform.png)

### SPI Chip-Select Controller
![SPI Chip Select Waveform](output_screenshots/tb_spi_cs_ctrl_waveform.png)

### SPI State Machine
![SPI FSM Waveform](output_screenshots/tb_spi_fsm_waveform.png)

### SPI Master Integration
![SPI Master Waveform](output_screenshots/tb_spi_master_waveform.png)

### SPI Shift Register
![SPI Shift Register Waveform](output_screenshots/tb_spi_shift_reg_waveform.png)

## Tools Used
- Vivado
- Vitis
- Verilog
- C
- Zybo Z7
- Digilent PMOD ALS

## Notes
- Some Vivado-generated files are included as part of the project structure and support project recreation.
- The custom SPI controller source and testbenches are separately maintained for clarity and reuse.
- The project is intended to demonstrate both correct digital design methodology and clear software-driven verification of custom IP.
