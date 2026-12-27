# AMBA APB Protocol Design and Verification Using SystemVerilog

## 1. Project Overview

This project focuses on the **design and verification of the AMBA Advanced Peripheral Bus (APB) protocol** using SystemVerilog in Xilinx Vivado.

The project implements an APB-based communication system and a class-based SystemVerilog verification environment to verify read and write transactions.

The verification environment follows a modular architecture consisting of a Generator, Driver, Monitor, Agent, Scoreboard, Environment, and Test. These components work together to generate stimulus, drive transactions to the DUT, observe protocol activity, and verify the expected behavior.

The project also includes APB Read and Write timing diagrams to illustrate the protocol's transaction flow and signal behavior.

## 2. Project Objectives

- Understand the architecture and working principles of the AMBA APB protocol.
- Implement APB Master-Slave communication.
- Develop read and write transaction mechanisms.
- Build a modular class-based SystemVerilog testbench.
- Generate randomized or directed transaction stimulus.
- Monitor APB interface signals and transaction behavior.
- Verify DUT responses using a scoreboard.
- Analyze simulation waveforms using Vivado simulation tools.

## 3. AMBA APB Protocol Introduction

**AMBA APB (Advanced Peripheral Bus)** is a low-bandwidth, low-power peripheral communication protocol defined as part of the ARM AMBA architecture.

It is commonly used for communication with memory-mapped peripherals such as:

- UART
- SPI
- GPIO
- Timers
- Control and status registers

APB uses a simple, non-pipelined communication mechanism based on two primary phases: Setup and Access.

### APB Architecture

The communication architecture consists of:

- **APB Master:** Initiates transactions by providing the address, control, and write data.
- **APB Slave:** Responds to the selected transaction by accepting write data or providing read data.
- **Address Selection:** Determines the peripheral targeted by the transaction.

## 4. APB Interface Signals

| Signal | Description |
|---|---|
| PCLK | APB clock signal |
| PRESETn | Active-low reset signal |
| PADDR | Address bus |
| PSEL | Selects the target peripheral |
| PENABLE | Indicates the Access phase |
| PWRITE | Selects Read or Write operation |
| PWDATA | Write data from Master |
| PRDATA | Read data from Slave |
| PREADY | Indicates that the Slave is ready |
| PSLVERR | Indicates a transfer error |

## 5. APB Protocol Working

The APB protocol uses a three-state Finite State Machine (FSM) to control bus transactions. These states are **IDLE, SETUP, and ACCESS**.

The actual APB transfer consists of two phases: **SETUP and ACCESS**.

### 5.1 IDLE State
- No APB transfer is active.
- PSEL = 0
- PENABLE = 0
- The Master waits for a transfer request.

### 5.2 SETUP Phase
- The Master selects the target Slave by asserting PSEL HIGH.
- The address is driven onto PADDR.
- PWRITE determines whether the operation is Read or Write.
- For Write transactions, PWDATA is also driven.
- PENABLE remains LOW.
- The FSM transitions to ACCESS in the next clock cycle.

### 5.3 ACCESS Phase
- PENABLE is asserted HIGH while PSEL remains HIGH.
- The selected Slave performs the requested operation.
- PREADY indicates whether the Slave is ready to complete the transfer.
- If PREADY is LOW, the FSM remains in ACCESS.
- When PREADY becomes HIGH, the transfer completes.
- The FSM returns to IDLE or proceeds directly to SETUP for the next transfer.
---

## 6. APB Read Operation

A Read Operation transfers data from the selected APB Slave to the Master.

### Transaction Sequence

1. The Master selects the target Slave using PSEL.
2. The requested register address is placed on PADDR.
3. PWRITE is driven LOW to indicate a Read operation.
4. PENABLE becomes HIGH to initiate the Access phase.
5. The selected Slave provides the requested data on PRDATA.
6. The Master samples PRDATA when PREADY is HIGH during the Access phase.
7. The transaction completes, and the control signals return to the Idle condition.

### Read Operation Timing Diagram

![APB Read Operation](Read_Operation.png)

### Timing Diagram Explanation

- **PCLK:** Synchronizes the complete APB transaction.
- **PADDR:** Carries the address of the register being accessed.
- **PSEL:** Selects the target Slave.
- **PENABLE:** Indicates the Access phase.
- **PWRITE:** Remains LOW during the Read transaction.
- **PRDATA:** Carries the data returned by the Slave.
- **PREADY:** Indicates completion readiness.

The Read transaction is completed at the active clock edge when PSEL, PENABLE, and PREADY are HIGH.

---

## 7. APB Write Operation

A Write Operation transfers data from the APB Master to the selected APB Slave.

### Transaction Sequence

1. The Master selects the target Slave using PSEL.
2. The target address is driven on PADDR.
3. PWRITE is driven HIGH to indicate a Write operation.
4. The write data is placed on PWDATA.
5. PENABLE is asserted HIGH to enter the Access phase.
6. The selected Slave accepts the write data when PREADY is HIGH.
7. The transaction completes, and the control signals return to the Idle condition.

### Write Operation Timing Diagram

![APB Write Operation](Write_operation.png)

### Timing Diagram Explanation

- **PCLK:** Synchronizes the Write transaction.
- **PADDR:** Specifies the destination register address.
- **PSEL:** Selects the target peripheral.
- **PENABLE:** Indicates the Access phase.
- **PWRITE:** Remains HIGH during the Write transaction.
- **PWDATA:** Carries the data to be written into the selected Slave.
- **PREADY:** Indicates that the Slave is ready to complete the transfer.

The Write transaction completes when PSEL, PENABLE, and PREADY are HIGH at the active clock edge.

---

## 8. Verification Environment Architecture

The project uses a modular, class-based SystemVerilog verification environment.

Each component has a dedicated responsibility, making the testbench easier to understand, maintain, and extend.

### Verification Components

| Component | Responsibility |
|---|---|
| Interface | Connects the testbench to the DUT through APB signals |
| Transaction | Defines the APB transaction data structure |
| Generator | Generates transaction stimulus |
| Driver | Drives generated transactions onto the APB interface |
| Monitor | Observes APB signals and collects transaction information |
| Agent | Groups and coordinates verification components |
| Scoreboard | Checks and compares expected and actual transaction results |
| Environment | Integrates the verification components |
| Test | Controls the overall verification execution |

### Verification Flow

The overall transaction flow is:

**Generator → Driver → DUT → Monitor → Scoreboard**

The Agent organizes the verification components, while the Environment integrates them. The Test controls the execution of the verification process.

---

## 9. Top Module and Testbench Integration

The `top` module acts as the main simulation entry point. It connects the DUT with the APB interface and initializes the verification environment.

It also generates the clock and reset signals, enables waveform dumping, and starts test execution.

### 9.1 Timescale Declaration

```systemverilog
`timescale 1ns / 1ps
```

Defines the simulation time unit as 1 ns and the time precision as 1 ps.

This allows delays such as `#5` to represent 5 ns.

### 9.2 Testbench Dependency Inclusion

```systemverilog
`include "interface.sv"
`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "agent.sv"
`include "scoreboard.sv"
`include "enviroment.sv"
`include "test.sv"
```

All verification files are included in dependency order so that the required classes and definitions are available before they are referenced.

### 9.3 Clock Generation

```systemverilog
bit PCLK;

initial begin
    PCLK = 0;
    forever #5 PCLK = ~PCLK;
end
```

The clock starts at logic LOW and toggles every 5 ns.

Therefore:

- Clock period = 10 ns.
- Clock frequency = 100 MHz.
- Duty cycle = 50%.

The clock is used to synchronize the APB transactions.

### 9.4 Interface Instantiation

```systemverilog
apb_interface intf(PCLK);
```

Instantiates the APB interface and connects it to the generated clock.

The interface provides a common connection between the DUT and the verification environment.

The testbench uses interface modports to provide separate access for the Master and Monitor components.

### 9.5 Waveform Generation

```systemverilog
initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, top);
end
```

This block enables waveform dumping.

- `$dumpfile` specifies the output waveform filename.
- `$dumpvars(0, top)` records signals and hierarchy under the top module.

The generated VCD file can be used to inspect signal transitions and debug APB transactions.

### 9.6 DUT Instantiation

```systemverilog
AMBA_APB dut (
    .P_clk    (PCLK),
    .P_rst    (~intf.PRESETn),
    .P_addr   (intf.PADDR),
    .P_selx   (intf.PSEL),
    .P_enable (intf.PENABLE),
    .P_write  (intf.PWRITE),
    .P_wdata  (intf.PWDATA),
    .P_ready  (intf.PREADY),
    .P_slverr (intf.PSLVERR),
    .P_rdata  (intf.PRDATA)
);
```

Instantiates the AMBA APB design and connects its ports to the APB interface.

The DUT receives clock, reset, address, selection, enable, write control, and write data signals.

It returns the ready, slave error, and read data signals.

**Important:** The reset connection uses `~intf.PRESETn` because the interface reset is active-LOW, whereas the DUT reset port is connected as an active-HIGH reset.

### 9.7 Test Class Instantiation

```systemverilog
test test_h;

initial begin
    test_h = new(intf.MASTER, intf.MONITOR);

    wait(intf.PRESETn == 1);

    test_h.run();
end
```

This block creates the test class object and starts the verification process.

- `test test_h;` declares a handle for the test class.
- `new(intf.MASTER, intf.MONITOR)` constructs the test object and passes the Master and Monitor interface modports.
- `wait(intf.PRESETn == 1)` ensures that reset is released before test execution.
- `test_h.run()` starts the test sequence.

This approach separates test execution from the top-level module and keeps the testbench modular.

### 9.8 Reset Generation

```systemverilog
initial begin

    intf.PRESETn = 0;

    intf.PADDR   = 0;
    intf.PSEL    = 0;
    intf.PENABLE = 0;
    intf.PWRITE  = 0;
    intf.PWDATA  = 0;

    repeat (5)
        @(posedge PCLK);

    intf.PRESETn = 1;

    $display("[TOP] RESET RELEASED");

end
```

This block initializes the APB interface and generates the reset sequence.

1. PRESETn is asserted LOW.
2. APB control and data signals are initialized.
3. The simulation waits for five positive clock edges.
4. PRESETn is driven HIGH to release reset.
5. A message is printed to indicate reset release.

The test execution waits for this reset release before starting.

---

## 10. Simulation and Verification Workflow

The project uses Xilinx Vivado for RTL development and simulation.

The overall workflow is:

1. Develop the APB RTL design.
2. Create the SystemVerilog interface.
3. Define transaction-level stimulus.
4. Develop the Generator and Driver.
5. Implement the Monitor and Scoreboard.
6. Integrate components using Agent and Environment.
7. Instantiate the Test in the top module.
8. Generate clock and reset.
9. Execute the simulation.
10. Inspect waveform behavior and verify transactions.

### Verification Scenarios

| Scenario | Verification Objective |
|---|---|
| Read Transaction | Check Slave-to-Master data transfer |
| Write Transaction | Check Master-to-Slave data transfer |
| Address Selection | Check target peripheral selection |
| Setup Phase | Check PSEL and PENABLE sequencing |
| Access Phase | Check transfer control signals |
| Wait States | Check behavior when PREADY is LOW |
| Reset | Check initialization and reset behavior |

---

## 11. Tools and Technologies

| Category | Technology |
|---|---|
| Hardware Description Language | SystemVerilog |
| Protocol | AMBA APB |
| RTL Design | SystemVerilog |
| Verification | Class-Based SystemVerilog Testbench |
| Simulation | Xilinx Vivado |
| Waveform Analysis | VCD / Waveform Viewer |

## 12. Key Learning Outcomes

Through this project, I gained practical experience in:

- Understanding AMBA APB protocol architecture.
- Implementing Master-Slave peripheral communication.
- Understanding Setup and Access phases.
- Developing modular SystemVerilog verification components.
- Working with SystemVerilog classes and constructors.
- Understanding virtual interfaces and modports.
- Generating and driving transaction-level stimulus.
- Monitoring DUT activity and checking transaction results.
- Integrating verification components through an Environment.
- Debugging RTL behavior through simulation waveforms.

## 13. Future Enhancements

- Extend the testbench using the Universal Verification Methodology (UVM).
- Implement functional coverage for APB transactions.
- Add SystemVerilog Assertions (SVA) for protocol checking.
- Expand randomized testing and corner-case scenarios.
- Improve automated checking and regression testing.

---

## Repository Structure

```text
AMBA_APB/
│
├── Design/
│   └── Design.sv
│
├── Testbench/
│   ├── interface.sv
│   ├── transaction.sv
│   ├── generator.sv
│   ├── driver.sv
│   ├── monitor.sv
│   ├── agent.sv
│   ├── scoreboard.sv
│   ├── enviroment.sv
│   └── test.sv
│
├── Read_Operation.png
├── Write_operation.png
│
└── README.md
```

## Author

**Aryan Singh**

B.Tech – Electronics and Communication Engineering

**Project:** AMBA APB Protocol Design and Verification Using SystemVerilog

**Focus Areas:** RTL Design | SystemVerilog | Design Verification | Digital Design
