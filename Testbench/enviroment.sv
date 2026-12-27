
class environment;

  // Component Handles
  agent      agt;
  scoreboard scb;

  // Mailbox
  mailbox mon2scb;

  // Virtual Interfaces
  virtual apb_interface.MASTER  master_vif;
  virtual apb_interface.MONITOR monitor_vif;


  // Constructor
  function new(virtual apb_interface.MASTER master_vif,
               virtual apb_interface.MONITOR monitor_vif);

    this.master_vif  = master_vif;
    this.monitor_vif = monitor_vif;

    // Create Mailbox
    mon2scb = new();

    // Create Agent
    agt = new(master_vif, monitor_vif, mon2scb);

    // Create Scoreboard
    scb = new(mon2scb);

  endfunction


  // Run Environment
  task run();

    fork

      // Run Agent
      agt.run();

      // Run Scoreboard
      scb.run();

    join_none

  endtask


  // Report
  function void report();

    scb.report();

  endfunction

endclass
