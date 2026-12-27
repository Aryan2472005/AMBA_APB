
`timescale 1ns / 1ps

//==================================================
// INCLUDE TESTBENCH FILES IN DEPENDENCY ORDER
//==================================================
`include "interface.sv"
`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "agent.sv"
`include "scoreboard.sv"
`include "enviroment.sv"
`include "test.sv"


//==================================================
// TOP MODULE
//==================================================

module top;

    // Clock
    bit PCLK;

    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    // Interface
    apb_interface intf(PCLK);
  
  
  //==================================================
  // WAVEFORM GENERATION
  //==================================================

  initial begin
      $dumpfile("dump.vcd");
      $dumpvars(0, top);
  end

    // DUT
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

    // Test handle
    test test_h;

    // Reset generation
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

    // Test execution
    initial begin

        test_h = new(intf.MASTER, intf.MONITOR);

        wait(intf.PRESETn == 1);

        test_h.run();

    end

endmodule
