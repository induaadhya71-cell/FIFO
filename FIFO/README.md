# Synchronous FIFO Using Verilog

## Overview

This project implements a **Synchronous FIFO (First-In, First-Out) memory** using Verilog HDL.

A FIFO is a memory structure in which the first data written into the memory is the first data read from it.

This project implements an **8-bit wide, 8-entry synchronous FIFO** using memory, read/write pointers, and a data counter.

## Features

* 8-bit data width
* 8 storage locations
* Synchronous read and write operations
* FIFO `full` flag
* FIFO `empty` flag
* Read pointer
* Write pointer
* Data counter
* Asynchronous reset
* Verilog RTL implementation
* Self-checking testbench
* VCD waveform generation
* Simulation using Icarus Verilog and GTKWave

## Repository Structure

```text
fifo-verilog/
│
├── README.md
├── .gitignore
│
├── rtl/
│   └── sync_fifo.v
│
├── tb/
│   └── sync_fifo_tb.v
│
└── sim/
    └── simulation_results.md
```

## What is a FIFO?

FIFO stands for **First-In, First-Out**.

The data that enters the FIFO first will be the first data to leave it.

For example:

```text
Write:
11 → 22 → 33 → 44

Read:
11 → 22 → 33 → 44
```

The order of the data is preserved.

## FIFO Architecture

The FIFO contains:

1. Memory array
2. Write pointer
3. Read pointer
4. Counter
5. Full flag
6. Empty flag

Conceptually:

```text
              +------------------+
              |                  |
din ---------->    FIFO Memory   |
              |                  |
              +------------------+
                    ^        ^
                    |        |
              Write Pointer  Read Pointer
                    |        |
                   wr_en    rd_en

                    |
                    v
                 Counter
                    |
              +-----+-----+
              |           |
            FULL        EMPTY
```

## Parameters

| Parameter        |   Value |
| ---------------- | ------: |
| Data Width       |  8 bits |
| FIFO Depth       |       8 |
| Address Width    |  3 bits |
| Storage Capacity | 64 bits |

The total storage capacity is:

```text
8 entries × 8 bits = 64 bits
```

## Inputs

### `clk`

Clock signal used for FIFO operations.

### `reset`

Resets the FIFO.

After reset:

```text
write pointer = 0
read pointer  = 0
count         = 0
empty         = 1
full          = 0
```

### `wr_en`

Write enable.

When `wr_en = 1` and the FIFO is not full, data is written into the FIFO.

### `rd_en`

Read enable.

When `rd_en = 1` and the FIFO is not empty, data is read from the FIFO.

### `din`

Input data.

The default data width is 8 bits.

## Outputs

### `dout`

Data read from the FIFO.

### `full`

Indicates that the FIFO cannot accept another write.

```text
full = 1
```

means the FIFO is full.

### `empty`

Indicates that the FIFO does not contain any data.

```text
empty = 1
```

means the FIFO is empty.

## FIFO Operation

### Write Operation

When:

```text
wr_en = 1
full  = 0
```

the input data is stored in the memory.

The write pointer is then incremented.

```text
din → FIFO memory
       |
       v
write pointer + 1
```

### Read Operation

When:

```text
rd_en = 1
empty = 0
```

data is read from the memory.

The read pointer is then incremented.

```text
FIFO memory
     |
     v
   dout

read pointer + 1
```

## FIFO Status

The FIFO uses a counter to determine whether it is empty or full.

### Empty

```text
count = 0
```

Therefore:

```text
empty = 1
```

### Full

```text
count = DEPTH
```

Therefore:

```text
full = 1
```

## FIFO Example

Suppose the following values are written:

```text
11
22
33
44
```

The FIFO contains:

```text
+----+------+
|Pos | Data |
+----+------+
| 0  |  11  |
| 1  |  22  |
| 2  |  33  |
| 3  |  44  |
+----+------+
```

Reading from the FIFO produces:

```text
11
22
33
44
```

This demonstrates the First-In-First-Out principle.

## Testbench

The testbench verifies:

1. FIFO reset
2. Empty flag
3. Data write
4. FIFO read
5. FIFO ordering
6. Empty condition after reading
7. Filling the FIFO
8. Full flag

## Test Cases

### Test 1: Reset

After reset:

```text
empty = 1
full  = 0
```

### Test 2: Write

The following data is written:

```text
11
22
33
44
```

### Test 3: Read

The data is read in the following order:

```text
11
22
33
44
```

The order confirms FIFO operation.

### Test 4: Empty

After all four values are read:

```text
empty = 1
```

### Test 5: Full

Eight values are written:

```text
A1
A2
A3
A4
A5
A6
A7
A8
```

The expected result is:

```text
full = 1
```

## Simulation

This project can be simulated using:

* Icarus Verilog
* GTKWave

### Install tools

For Ubuntu/Debian:

```bash
sudo apt update
sudo apt install iverilog gtkwave
```

## Compile

From the project root:

```bash
iverilog -o fifo_sim rtl/sync_fifo.v tb/sync_fifo_tb.v
```

## Run

```bash
vvp fifo_sim
```

The testbench creates a waveform file:

```text
fifo.vcd
```

## View Waveform

```bash
gtkwave fifo.vcd
```

Add these signals to the waveform:

```text
clk
reset
wr_en
rd_en
din
dout
full
empty
dut.wr_ptr
dut.rd_ptr
dut.count
```

## Expected Simulation Output

```text
----------------------------------------
FIFO CONTROLLER SIMULATION
----------------------------------------
PASS: FIFO is empty after reset

Writing data into FIFO...
PASS: FIFO contains data

Reading data from FIFO...
PASS: Read data = 11, Expected = 11
PASS: Read data = 22, Expected = 22
PASS: Read data = 33, Expected = 33
PASS: Read data = 44, Expected = 44

PASS: FIFO is empty after reading all data

Filling FIFO...
PASS: FIFO full flag asserted

----------------------------------------
PASS COUNT = 8
FAIL COUNT = 0
----------------------------------------
ALL TESTS PASSED
```

## Applications

FIFO memories are commonly used in:

* Digital communication
* UART interfaces
* Data buffering
* Processor peripherals
* Network interfaces
* Audio/video processing
* Clock-domain data buffering
* FPGA designs
* SoC designs

## Advantages

* Maintains data order
* Simple read/write interface
* Prevents reading from an empty FIFO
* Prevents writing to a full FIFO
* Useful for temporary data storage

## Future Improvements

This project can be extended with:

* Parameterized FIFO depth
* Parameterized data width
* Asynchronous FIFO
* Separate read/write clocks
* Almost-full flag
* Almost-empty flag
* Error flags
* Simultaneous read/write optimization
* SystemVerilog assertions
* FPGA implementation

## Tools Used

* Verilog HDL
* Icarus Verilog
* GTKWave
* Git
* GitHub

## Author

**FIFO Design Using Verilog HDL**

A digital design project demonstrating FIFO architecture, RTL design, verification, and simulation.
