# Asynchronous Parallel I/O Chip

## Overview

This repository contains a code-only version of my ECE 4525 Digital Design project implementing an asynchronous parallel I/O chip in VHDL. The design is modeled after a parallel I/O interface that allows a user to write 8-bit data to a peripheral and read stored/status data.

The project supports two operating modes:

- **Mode 0: Basic output** — user-provided 8-bit data is written to the data register and displayed on the output peripheral.
- **Mode 1: Strobed output** — output transfer uses handshake signals such as `ACK`, `OBF`, `INTE`, and `INTR` to coordinate peripheral readiness and interrupt behavior.

My original class project included asynchronous sequential logic design, K-map derivation, behavioral simulation, schematic review, and a physical FPGA prototype using a Nexys A7 board.

## Privacy and Sharing Notice

This repo is intentionally **code-only**. It does **not** include the original report document, screenshots, simulation images, prototype photos, handwritten design pages, or any private course materials.

Only source-style files needed to recreate the HDL project structure are included:

- VHDL source
- XDC constraints
- Vivado TCL simulation commands
- Documentation written specifically for this repo


## Main Signals

| Signal | Direction | Description |
|---|---|---|
| `D[7:0]` | Bidirectional | 8-bit data bus |
| `P[7:0]` | Output | 8-bit peripheral output bus |
| `RESET` | Input | Resets control/data state |
| `CE` | Input | Active-low chip enable |
| `RD` | Input | Read control |
| `WR` | Input | Write control |
| `ACK` | Input | Peripheral acknowledge for strobed output mode |
| `A0` | Input | Address select for data vs. control/status access |
| `OBF` | Output | Output buffer full status |
| `INTE` | Output | Interrupt enable status |
| `INTR` | Output | Interrupt request output |
| `CR[1:0]` | Output | Control register debug output |
| `Y1`, `Y2` | Inout | Asynchronous state variables |
| `OE` | Inout | Output enable / input buffer control |

## Design Summary

The design uses asynchronous sequential logic and combinational logic. State variables `Y1` and `Y2` represent the asynchronous state of the handshaking circuit. The status register is derived from the current state and control register values.

Important design behavior:

- `RESET` clears the control and data register state.
- `A0 = 0` selects data register operations.
- `A0 = 1` selects control/status register operations.
- Mode 0 provides direct basic output behavior.
- Mode 1 uses strobed output and interrupt behavior.
- `ACK` is used to clear or advance the handshake sequence.
- `OBF`, `INTE`, and `INTR` provide status/interrupt information.

## Files

### `src/i82C55A_PIO.vhd`

Top-level VHDL entity for the asynchronous parallel I/O chip. It contains:

- Data register logic
- Control register logic
- Status register logic
- Read/write bus behavior
- Peripheral output behavior
- Asynchronous handshake state logic
- Debug outputs for FPGA LEDs

### `constraints/nexys_a7_parallel_io.xdc`

Vivado constraints file mapping the project signals to Nexys A7 pins, LEDs, and Pmod headers.

### `sim/project2_test.tcl`

Vivado simulation script that applies stimulus to reset the design, test Mode 0 writes, test Mode 1 control/status behavior, generate acknowledge pulses, read the status register, and write multiple data patterns to the peripheral output.

## How to Use in Vivado

1. Create a new Vivado RTL project.
2. Add `i82C55A_PIO.vhd` as a design source.
3. Add `nexys_a7_parallel_io.xdc` as a constraints file.
4. Set `i82C55A_PIO` as the top-level entity.
5. Run synthesis, implementation, or behavioral simulation.
6. For simulation, source or run `sim/project2_test.tcl` in the Vivado TCL console.

## Simulation Notes

The TCL script applies the same general test sequence used in the project report:

- Reset and initialize inputs
- Test read/write behavior with and without chip enable
- Write Mode 0 control values
- Write data patterns such as `0x5A` and `0xA5`
- Write Mode 1 control values
- Read status register values
- Generate `ACK` pulses
- Reset and repeat with another control configuration

## Hardware Notes

The original prototype used:

- Nexys A7 FPGA board
- Breadboards
- DIP switches
- Buffers
- LEDs
- 3.3 V supply
- Pmod header wiring

The `.xdc` file contains the pin assignments used for that physical prototype. Review pin assignments before using a different FPGA board or revised wiring setup.

## Important Note About Asynchronous Logic

This design intentionally uses combinational feedback for asynchronous state variables `Y1` and `Y2`. The constraints file includes settings for combinational loop warnings and `ALLOW_COMBINATORIAL_LOOPS`. This is expected for the class project but should be handled carefully in real hardware designs.


## Technologies Used

- VHDL
- Vivado
- XDC constraints
- FPGA prototyping
- Asynchronous sequential logic
- Combinational logic
- Nexys A7

## Author

Kyle Gilbert  
Computer Engineering  
Western Michigan University
