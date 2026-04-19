/*
 * Application: SPI Sensor SoC Integration Control Program
 * Purpose:
 *   Provides a serial terminal menu for verifying and controlling the
 *   custom AXI-Lite SPI controller connected to the PMOD ALS sensor.
 * Author: Andy Ha
 */

#include <stdio.h>
#include <stdint.h>
#include "xil_printf.h"
#include "xparameters.h"
#include "xil_io.h"
#include "sleep.h"

#define SPI_CTRL_BASE          0x43C00000
#define FPGA_REV_REG           0x00
#define SW_RST_REG             0x04
#define SPI_CTRL_REG           0x08
#define SPI_STATUS_REG         0x0C
#define SPI_TX_REG             0x10
#define SPI_RX_REG             0x14
#define SPI_CLK_DIV_REG        0x18

#define SPI_CTRL_START_EN      0x03
#define SPI_CTRL_ENABLE_ONLY   0x02
#define SPI_CTRL_DISABLE       0x00
#define SPI_SW_RESET_ASSERT    0x01
#define SPI_STATUS_BUSY_MASK   0x01
#define SPI_LIGHT_SHIFT        5
#define SPI_LIGHT_MASK         0xFF
#define SPI_TRANSFER_TIMEOUT_US 100000U
#define SPI_CONSECUTIVE_READS  16
#define SPI_SAMPLE_DELAY_US    100000U
#define SYS_CLK_HZ             50000000U
#define SPI_INVALID_SAMPLE     UINT16_MAX

#define SPI_WriteReg(Offset, Data) Xil_Out32(SPI_CTRL_BASE + (Offset), (Data))
#define SPI_ReadReg(Offset)        Xil_In32(SPI_CTRL_BASE + (Offset))

static void print_application_menu(void);
static void print_command_prompt(void);
static uint16_t read_spi_sample(void);
static uint8_t extract_light_level(uint16_t raw_sample);

int main() {
    char key_input;
    uint16_t raw_rx;
    uint8_t light_level;
    uint32_t new_div;
    unsigned int new_div_input;
    uint32_t actual_div;
    uint32_t sclk_freq;
    uint8_t min_val, max_val;
    uint32_t sum;
    uint8_t samples_collected;

    /* Show the command menu once at startup. */
    print_application_menu();

    while (1) {
        print_command_prompt();

        /* Skip terminal newline characters so the prompt appears once per command. */
        do {
            key_input = inbyte();
        } while (key_input == '\r' || key_input == '\n');

        xil_printf("%c\r\n", key_input);

        switch (key_input) {
            case '1':
                xil_printf("\r\n--- Single SPI Read ---\r\n");
                raw_rx = read_spi_sample();
                if (raw_rx == SPI_INVALID_SAMPLE) {
                    break;
                }

                light_level = extract_light_level(raw_rx);
                xil_printf("Raw 16-bit Data: 0x%04X\r\n", raw_rx);
                xil_printf("8-bit Light Level: %d\r\n", light_level);
                break;

            case '2':
                SPI_WriteReg(SPI_CTRL_REG, SPI_CTRL_ENABLE_ONLY);
                xil_printf("\r\nSPI controller enabled.\r\n");
                break;

            case '3':
                SPI_WriteReg(SPI_CTRL_REG, SPI_CTRL_DISABLE);
                xil_printf("\r\nSPI controller disabled.\r\n");
                break;

            case '4':
                xil_printf("\r\n--- Register Status (7 Registers) ---\r\n");
                xil_printf("1. FPGA_REV_REG    (0x00): 0x%08X\r\n", SPI_ReadReg(FPGA_REV_REG));
                xil_printf("2. SW_RST_REG      (0x04): 0x%08X\r\n", SPI_ReadReg(SW_RST_REG));
                xil_printf("3. SPI_CTRL_REG    (0x08): 0x%08X\r\n", SPI_ReadReg(SPI_CTRL_REG));
                xil_printf("4. SPI_STATUS_REG  (0x0C): 0x%08X\r\n", SPI_ReadReg(SPI_STATUS_REG));
                xil_printf("5. SPI_TX_REG      (0x10): 0x%08X\r\n", SPI_ReadReg(SPI_TX_REG));
                xil_printf("6. SPI_RX_REG      (0x14): 0x%08X\r\n", SPI_ReadReg(SPI_RX_REG));
                xil_printf("7. SPI_CLK_DIV_REG (0x18): 0x%08X\r\n", SPI_ReadReg(SPI_CLK_DIV_REG));

                raw_rx = (uint16_t)SPI_ReadReg(SPI_RX_REG);
                light_level = extract_light_level(raw_rx);
                xil_printf("Current Light Level: %d\r\n", light_level);
                break;

            case '5':
                xil_printf("\r\nEnter new CLK_DIV value (Hex, e.g., 18): ");
                scanf("%x", &new_div_input);
                new_div = (uint32_t)new_div_input;
                xil_printf("%X\r\n", new_div_input);
                xil_printf("Entered CLK_DIV value: 0x%02X\r\n", new_div);

                SPI_WriteReg(SPI_CLK_DIV_REG, new_div);
                actual_div = SPI_ReadReg(SPI_CLK_DIV_REG);

                /* The lab specifies: SCLK = sys_clk / (2 * (CLK_DIV + 1)). */
                sclk_freq = SYS_CLK_HZ / (2U * (actual_div + 1U));

                xil_printf("\r\nNew CLK_DIV Value: 0x%02X\r\n", actual_div);
                xil_printf("Resulting SCLK Frequency: %lu Hz\r\n", sclk_freq);
                break;

            case '6':
                xil_printf("\r\n--- 16 Consecutive Reads ---\r\n");
                min_val = 255;
                max_val = 0;
                sum = 0;
                samples_collected = 0;

                for (int i = 0; i < SPI_CONSECUTIVE_READS; i++) {
                    raw_rx = read_spi_sample();
                    if (raw_rx == SPI_INVALID_SAMPLE) {
                        xil_printf("Consecutive read sequence aborted after %d sample(s).\r\n",
                                   samples_collected);
                        break;
                    }

                    light_level = extract_light_level(raw_rx);
                    xil_printf("Sample %d: %d\r\n", i + 1, light_level);

                    if (light_level < min_val) min_val = light_level;
                    if (light_level > max_val) max_val = light_level;
                    sum += light_level;
                    samples_collected++;

                    usleep(SPI_SAMPLE_DELAY_US);
                }

                if (samples_collected == SPI_CONSECUTIVE_READS) {
                    xil_printf("\r\nStatistics:\r\n");
                    xil_printf("Minimum: %d\r\n", min_val);
                    xil_printf("Average: %lu\r\n",
                               (unsigned long)(sum / SPI_CONSECUTIVE_READS));
                    xil_printf("Maximum: %d\r\n", max_val);
                }
                break;

            case 'h':
                print_application_menu();
                break;

            case 'r':
                SPI_WriteReg(SW_RST_REG, SPI_SW_RESET_ASSERT);
                xil_printf("\r\nSoftware reset initiated.\r\n");
                break;

            default:
                xil_printf("\r\nInvalid command. Press 'h' for menu.\r\n");
                break;
        }
    }
    return 0;
}

static uint16_t read_spi_sample(void) {
    uint32_t timeout_us = SPI_TRANSFER_TIMEOUT_US;

    /* The PMOD ALS ignores MOSI, so zero is sufficient to clock in a sample. */
    SPI_WriteReg(SPI_TX_REG, 0x0000);
    SPI_WriteReg(SPI_CTRL_REG, SPI_CTRL_START_EN);

    /*
     * Give the AXI-side control logic a brief moment to reflect the new BUSY
     * state before entering the polling loop.
     */
    usleep(1);

    /*
     * The lab requires BUSY polling with a timeout. Poll in 1 us steps so the
     * software does not hang forever if the controller or PMOD connection fails.
     */
    while ((SPI_ReadReg(SPI_STATUS_REG) & SPI_STATUS_BUSY_MASK) != 0U) {
        if (timeout_us == 0U) {
            xil_printf("SPI transfer timed out while waiting for BUSY to clear.\r\n");
            return SPI_INVALID_SAMPLE;
        }

        usleep(1);
        timeout_us--;
    }

    /* Return the raw 16-bit frame captured in SPI_RX_REG. */
    return (uint16_t)SPI_ReadReg(SPI_RX_REG);
}

static uint8_t extract_light_level(uint16_t raw_sample) {
    return (uint8_t)((raw_sample >> SPI_LIGHT_SHIFT) & SPI_LIGHT_MASK);
}

static void print_application_menu(void) {
    xil_printf("\r\n=========================================\r\n");
    xil_printf(" SPI Sensor SoC Integration Controller\r\n");
    xil_printf(" Purpose: PMOD ALS SPI Verification\r\n");
    xil_printf(" Author: Andy Ha\r\n");
    xil_printf("=========================================\r\n");
    xil_printf(" Commands:\r\n");
    xil_printf(" '1': Perform a single SPI read\r\n");
    xil_printf(" '2': Enable the SPI controller\r\n");
    xil_printf(" '3': Disable the SPI controller\r\n");
    xil_printf(" '4': Display all SPI controller registers\r\n");
    xil_printf(" '5': Update the SPI clock divider\r\n");
    xil_printf(" '6': Capture 16 consecutive light samples\r\n");
    xil_printf(" 'h': Display this menu\r\n");
    xil_printf(" 'r': Initiate a software reset\r\n");
    xil_printf("=========================================\r\n");
}

static void print_command_prompt(void) {
    xil_printf("\r\nEnter command: ");
}
