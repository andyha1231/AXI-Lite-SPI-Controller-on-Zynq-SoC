# CORRECTED PMOD JA - ZYBO Z7-10
set_property PACKAGE_PIN N15 [get_ports {cs_n}]    ;# JA1
set_property PACKAGE_PIN L14 [get_ports {mosi}]    ;# JA2 (NC on ALS)
set_property PACKAGE_PIN K16 [get_ports {miso}]    ;# JA3
set_property PACKAGE_PIN K14 [get_ports {sclk}]    ;# JA4
set_property IOSTANDARD LVCMOS33 [get_ports {cs_n mosi miso sclk}]