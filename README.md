# MMIO-Controller-Verilog

An 8-bit Memory-Mapped I/O (MMIO) controller designed using Verilog HDL, with self-checking verification and FPGA synthesis analysis.

#Overview

This project implements a simple MMIO controller that allows a processor or external bus master to access peripheral registers through an address-based interface. The controller supports read and write operations for LED, status and control registers, along with read-only switch inputs.

#Features

1. 8-bit address bus and 8-bit data bus.
2. Four memory-mapped register locations.
3. Synchronous read and write operations.
4. Active-low asynchronous reset.
5. Independent register storage.
6. Invalid address handling.
7. Simultaneous read/write rejection.
8. Self-checking Verilog testbenches.
9. FPGA synthesis using AMD Vivado.

# Tools Used

1. Verilog HDL
2. Icarus Verilog
3. GTKWave
4. AMD Vivado 2026.2
5. Artix-7 FPGA device family

# Author

Aman Ghoroi
