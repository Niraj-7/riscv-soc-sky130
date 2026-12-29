# RISC-V SoC on SkyWater 130nm (Work in Progress)

A small RISC-V SoC built around the PicoRV32 core, targeting RTL-to-GDSII on the SkyWater 130nm PDK with OpenLane2.

## Architecture
- CPU: PicoRV32 (RV32I), from YosysHQ, unmodified
- Custom peripherals (written by me): UART TX, GPIO (8 tristate pins), Timer (countdown with interrupt)
- Bus: PicoRV32 native valid/ready memory interface with an address decoder and read-data mux

| Region | Base address |
|--------|--------------|
| RAM    | 0x00000000   |
| UART   | 0x10000000   |
| GPIO   | 0x10001000   |
| Timer  | 0x10002000   |

## Status
| Item | State |
|------|-------|
| OpenLane2 + Sky130 toolchain (dockerized) | Working. The SPM example completes all 78 stages with DRC, LVS and Antenna clean |
| RTL: gpio, timer, addr_decoder, memory, uart_tx | Written |
| UART memory-mapped bus interface | In progress |
| Top level (riscv_soc.v) | In progress, not yet complete or simulated |
| Testbench and simulation | Not started |
| OpenLane run on this SoC | Not started |

The DRC/LVS/Antenna results above are from the OpenLane SPM example used to validate the toolchain, not from this SoC.

## Known issues / next steps
- Finish UART bus interface and top-level integration
- Write testbench and simulate with Icarus Verilog
- memory.v models 256KB as registers, which is not practical for synthesis. Will reduce the size or use an SRAM macro
- Create OpenLane config, run the flow, and report area, timing and cell count

## Acknowledgements
PicoRV32 by Claire Xenia Wolf (YosysHQ), ISC license.