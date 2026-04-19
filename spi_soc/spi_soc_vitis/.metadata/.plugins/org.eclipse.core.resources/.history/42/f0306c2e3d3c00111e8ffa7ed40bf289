#include <stdio.h>
#include "xil_printf.h"
#include "xparameters.h"
#include "xil_io.h"
#include "sleep.h"

// --- Lab 6 Required Definitions ---
#define SPI_CTRL_BASE    0x43C00000
#define FPGA_REV_REG     0x00
#define SW_RST_REG       0x04
#define SPI_CTRL_REG     0x08
#define SPI_STATUS_REG   0x0C
#define SPI_TX_REG       0x10
#define SPI_RX_REG       0x14
#define SPI_CLK_DIV_REG  0x18

// Helper Macros
#define SPI_WriteReg(Offset, Data) Xil_Out32(SPI_CTRL_BASE + (Offset), (Data))
#define SPI_ReadReg(Offset)        Xil_In32(SPI_CTRL_BASE + (Offset))

// Function Prototypes
void print_menu();
void perform_single_read(u16 *raw_data, u8 *light_val);

int main() {
    char key_input;
    u16 raw_rx;
    u8 light_level;

    // Command 5 variables
    unsigned int new_div;
    u32 actual_div;
    u32 sclk_freq;

    // Command 6 variables
    u8 min_val, max_val;
    u32 sum;

    // Disable buffering for standard input so scanf/getchar works immediately
    setvbuf(stdin, NULL, _IONBF, 0);

    // Initial Menu Display
    print_menu();

    while (1) {
        // Read character from serial terminal
        key_input = inbyte();

        switch (key_input) {
            case '1': // Single SPI Read
                xil_printf("\r\n--- Single SPI Read ---\r\n");
                perform_single_read(&raw_rx, &light_level);
                xil_printf("Raw 16-bit Data: 0x%04X\r\n", raw_rx);
                xil_printf("8-bit Light Level: %d\r\n", light_level);
                break;

            case '2': // Enable SPI Controller
                SPI_WriteReg(SPI_CTRL_REG, 0x02); // SPI_EN = 1
                xil_printf("\r\nSPI Controller Enabled.\r\n");
                break;

            case '3': // Disable SPI Controller
                SPI_WriteReg(SPI_CTRL_REG, 0x00); // SPI_EN = 0
                xil_printf("\r\nSPI Controller Disabled.\r\n");
                break;

            case '4': // Read all registers
                xil_printf("\r\n--- Register Dump ---\r\n");
                xil_printf("FPGA_REV_REG    (0x00): 0x%08X\r\n", SPI_ReadReg(FPGA_REV_REG));
                xil_printf("SW_RST_REG      (0x04): 0x%08X\r\n", SPI_ReadReg(SW_RST_REG));
                xil_printf("SPI_CTRL_REG    (0x08): 0x%08X\r\n", SPI_ReadReg(SPI_CTRL_REG));
                xil_printf("SPI_STATUS_REG  (0x0C): 0x%08X\r\n", SPI_ReadReg(SPI_STATUS_REG));
                xil_printf("SPI_TX_REG      (0x10): 0x%08X\r\n", SPI_ReadReg(SPI_TX_REG));
                xil_printf("SPI_RX_REG      (0x14): 0x%08X\r\n", SPI_ReadReg(SPI_RX_REG));
                xil_printf("SPI_CLK_DIV_REG (0x18): 0x%08X\r\n", SPI_ReadReg(SPI_CLK_DIV_REG));

                raw_rx = SPI_ReadReg(SPI_RX_REG);
                light_level = (raw_rx >> 5) & 0xFF;
                xil_printf("Current Light Level: %d\r\n", light_level);
                break;

            case '5': // Set CLK_DIV
                xil_printf("\r\nEnter new CLK_DIV value (Hex, e.g., 18): ");
                scanf("%x", &new_div);

                SPI_WriteReg(SPI_CLK_DIV_REG, new_div);
                actual_div = SPI_ReadReg(SPI_CLK_DIV_REG);

                // Formula: SCLK = sys_clk / (2 * (CLK_DIV + 1))  | Sys_clk = 50MHz
                sclk_freq = 50000000 / (2 * (actual_div + 1));

                xil_printf("\r\nNew CLK_DIV Value: 0x%02X\r\n", actual_div);
                xil_printf("Resulting SCLK Frequency: %lu Hz\r\n", sclk_freq);
                break;

            case '6': // 16 Consecutive Reads
                xil_printf("\r\n--- 16 Consecutive Reads ---\r\n");
                min_val = 255;
                max_val = 0;
                sum = 0;

                for (int i = 0; i < 16; i++) {
                    perform_single_read(&raw_rx, &light_level);
                    xil_printf("Sample %d: %d\r\n", i+1, light_level);

                    if (light_level < min_val) min_val = light_level;
                    if (light_level > max_val) max_val = light_level;
                    sum += light_level;

                    usleep(100000); // 100 ms delay
                }

                xil_printf("\r\nStatistics:\r\n");
                xil_printf("Minimum: %d\r\n", min_val);
                xil_printf("Average: %ld\r\n", sum / 16);
                xil_printf("Maximum: %d\r\n", max_val);
                break;

            case 'h': // Help / Menu
                print_menu();
                break;

            case 'r': // Software Reset
                SPI_WriteReg(SW_RST_REG, 0x01);
                xil_printf("\r\nSoftware Reset Initiated.\r\n");
                break;

            default:
                // Ignore newline/carriage return characters from terminal
                if(key_input != '\r' && key_input != '\n') {
                    xil_printf("\r\nInvalid command. Press 'h' for menu.\r\n");
                }
                break;
        }
    }
    return 0;
}

void perform_single_read(u16 *raw_data, u8 *light_val) {
    // Write 0x0000 to SPI_TX_REG
    //SPI_WriteReg(SPI_TX_REG, 0x0000);
    SPI_WriteReg(SPI_TX_REG, 0xABCD);
    // Assert START and set SPI_EN (Write 0x03)
    SPI_WriteReg(SPI_CTRL_REG, 0x03);

    // Tiny delay to ensure 50MHz FPGA catches up to CPU to raise BUSY flag
    usleep(1);

    // Poll BUSY until clear (Bit 0 of STATUS)
    while ((SPI_ReadReg(SPI_STATUS_REG) & 0x01) == 1) {
        // Wait
    }

    // Read SPI_RX_REG
    *raw_data = SPI_ReadReg(SPI_RX_REG);

    // Extract 8-bit value: Result = (RX_DATA >> 5) & 0xFF
    *light_val = (*raw_data >> 5) & 0xFF;
}

void print_menu() {
    xil_printf("\r\n=========================================\r\n");
    xil_printf(" ECE 520/L - Lab 6\r\n");
    xil_printf(" SPI Sensor SoC Integration\r\n");
    xil_printf(" Developer: Andy Ha\r\n");
    xil_printf("=========================================\r\n");
    xil_printf(" Commands:\r\n");
    xil_printf(" '1': Single SPI Read\r\n");
    xil_printf(" '2': Enable SPI Controller\r\n");
    xil_printf(" '3': Disable SPI Controller\r\n");
    xil_printf(" '4': Dump all Registers\r\n");
    xil_printf(" '5': Set SPI Clock Divider\r\n");
    xil_printf(" '6': Perform 16 consecutive reads\r\n");
    xil_printf(" 'h': Display this menu\r\n");
    xil_printf(" 'r': Software Reset\r\n");
    xil_printf("=========================================\r\n");
    xil_printf("Enter command: ");
}
