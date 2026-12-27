# AMBA APB Protocol Design and Verification Using SystemVerilog

## Overview

This project implements and verifies an **AMBA Advanced Peripheral Bus (APB)** protocol using SystemVerilog.

The project focuses on understanding APB communication, implementing read and write transactions, and developing a structured verification environment to validate the functionality of the protocol.

The design demonstrates communication between an APB Master and multiple APB Slave peripherals, following the AMBA APB protocol specifications.

## Project Objectives

- Understand the architecture and working principles of the AMBA APB protocol.
- Implement APB Master and multiple Slave interfaces.
- Develop read and write transaction mechanisms.
- Understand the APB Setup and Access phases.
- Verify protocol functionality using SystemVerilog.
- Validate address decoding and peripheral selection.
- Analyze signal transitions and transaction timing through simulation waveforms.

## AMBA APB Protocol Introduction

**AMBA APB (Advanced Peripheral Bus)** is a part of the ARM AMBA bus architecture. It is designed for low-bandwidth, low-power peripheral communication.

APB is commonly used to connect peripheral devices such as:

- UART
- SPI
- GPIO
- Timers
- Memory-mapped control registers

Unlike high-performance AMBA protocols such as AXI, APB uses a simple, non-pipelined communication mechanism with a minimum of two phases for a successful transfer.

### APB Communication Architecture

The architecture consists of an APB Master and multiple APB Slaves.

- **APB Master:** Initiates transactions by providing the address, control, and write data signals.
- **APB Slave:** Responds to the selected transaction by providing read data or accepting write data.
- **Address Decoder:** Determines which slave should be selected based on the address.

## APB Interface Signals

| Signal | Description |
|---|---|
| PCLK | APB clock signal |
| PRESETn | Active-low reset signal |
| PADDR | Address bus |
| PSEL | Selects the target peripheral |
| PENABLE | Indicates the Access phase |
| PWRITE | Determines read or write operation |
| PWDATA | Data provided by the master during a write |
| PRDATA | Data returned by the slave during a read |
| PREADY | Indicates that the slave is ready to complete the transfer |
| PSLVERR | Indicates an error during a transfer |

## APB Protocol Operation

Every APB transfer consists of two main phases:

### 1. Setup Phase

- The Master asserts PSEL to select the target slave.
- The Master drives the address on PADDR.
- PWRITE determines whether the operation is a read or write.
- For write transactions, the Master also drives PWDATA.
- PENABLE remains LOW.

### 2. Access Phase

- The Master asserts PENABLE HIGH.
- The selected slave performs the requested operation.
- The transfer completes when both PSEL and PENABLE are HIGH and PREADY is HIGH.
- If PREADY is LOW, the Access phase is extended until the slave becomes ready.

After completion, the Master deasserts PENABLE and PSEL to end the transaction or proceeds to the next transfer.

---

## Read Operation

An APB Read Operation transfers data from a selected peripheral slave to the APB Master.

### Read Transaction Steps

1. **Idle State:** PSEL and PENABLE are LOW.
2. **Setup Phase:** The Master selects the target slave by asserting PSEL. The address is placed on PADDR, and PWRITE is driven LOW to indicate a read operation.
3. **Access Phase:** PENABLE is asserted HIGH while PSEL remains HIGH.
4. **Data Transfer:** The selected slave places the requested data on PRDATA.
5. **Transfer Completion:** When PREADY becomes HIGH, the Master captures the read data and the transaction completes.
6. **Return to Idle:** PENABLE and PSEL are deasserted.

### Read Operation Timing Diagram

![APB Read Operation](Read_Operation.png)

**Explanation of the Read Timing Diagram:**

- **PCLK:** Provides synchronization for all APB transactions.
- **PADDR:** Carries the address of the register being accessed.
- **PSEL:** Identifies the selected peripheral.
- **PENABLE:** Separates the Setup phase from the Access phase.
- **PWRITE:** Remains LOW throughout the read transaction.
- **PRDATA:** Carries the data returned by the selected slave.
- **PREADY:** Indicates when the slave has completed the read transaction.

The Master samples PRDATA when the transfer completes, i.e., at the active clock edge where PSEL, PENABLE, and PREADY are all HIGH.

---

## Write Operation

An APB Write Operation transfers data from the APB Master to a selected peripheral slave.

### Write Transaction Steps

1. **Idle State:** PSEL and PENABLE are LOW.
2. **Setup Phase:** The Master selects the target slave by asserting PSEL.
3. **Address and Control:** The Master drives the target address on PADDR and asserts PWRITE HIGH.
4. **Write Data:** The Master places the data to be written on PWDATA.
5. **Access Phase:** PENABLE is asserted HIGH while PSEL remains HIGH.
6. **Transfer Completion:** The selected slave accepts the write data when PREADY becomes HIGH.
7. **Return to Idle:** PENABLE and PSEL are deasserted after successful completion.

### Write Operation Timing Diagram

![APB Write Operation](Write_operation.png)

**Explanation of the Write Timing Diagram:**

- **PCLK:** Synchronizes the write transaction.
- **PADDR:** Contains the address of the target peripheral register.
- **PSEL:** Selects the intended APB Slave.
- **PENABLE:** Indicates the Access phase.
- **PWRITE:** Remains HIGH throughout the write transaction.
- **PWDATA:** Carries the data that the Master wants to write.
- **PREADY:** Indicates when the selected slave is ready to complete the transaction.

The selected slave accepts the write data at the completion of the Access phase when PSEL, PENABLE, and PREADY are all HIGH.

---

## Design and Verification Structure

The repository is organized into separate directories for RTL design and verification.

```text
AMBA_APB/
│
├── Design/
│   └── Design.sv
│
├── Testbench/
│   └── SystemVerilog verification files
│
├── Read_Operation.png
│
├── Write_operation.png
│
└── README.md
```

### Design Directory

Contains the synthesizable SystemVerilog implementation of the APB protocol, including the relevant Master and Slave functionality.

### Testbench Directory

Contains the SystemVerilog verification environment used to exercise the design and validate APB transactions.

The verification focus includes:

- APB Read Transactions.
- APB Write Transactions.
- Address and peripheral selection.
- Setup and Access phase sequencing.
- Control signal behavior.
- Data transfer validation.
- Slave response and wait-state handling.

## Verification Approach

The verification process focuses on validating the protocol behavior under different transaction scenarios.

The major verification scenarios include:

| Test Scenario | Verification Objective |
|---|---|
| Read Transaction | Verify data transfer from Slave to Master |
| Write Transaction | Verify data transfer from Master to Slave |
| Address Selection | Verify correct peripheral selection |
| Control Signals | Verify PSEL, PENABLE and PWRITE behavior |
| Wait States | Verify operation when PREADY is LOW |
| Reset | Verify initialization of the design |

## Tools and Technologies

- **HDL:** SystemVerilog
- **Design Methodology:** RTL Design
- **Verification:** SystemVerilog Testbench
- **Protocol:** AMBA APB
- **Simulation:** [Add your simulator name]
- **Waveform Analysis:** Simulation waveform viewer

## Key Learning Outcomes

Through this project, I gained practical experience in:

- Understanding AMBA APB protocol architecture.
- Implementing synchronous bus communication.
- Designing read and write transaction logic.
- Understanding Setup and Access phases.
- Working with Master–Slave communication.
- Developing SystemVerilog-based verification environments.
- Analyzing protocol timing and signal behavior.

## Future Improvements

- Develop a reusable UVM-based verification environment.
- Implement functional coverage for APB transactions.
- Add assertions for protocol compliance.
- Extend verification to cover additional corner cases.
- Improve automated checking using SystemVerilog scoreboards.

---

**Project Focus:** AMBA APB RTL Design and SystemVerilog-Based Verification.

**Author:** Aryan Singh
