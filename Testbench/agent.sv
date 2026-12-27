class agent;

  // Component Handles
  generator gen;
  driver    drv;
  monitor   mon;

  // Mailboxes
  mailbox gen2drv;
  mailbox mon2scb;

  // Virtual Interfaces
  virtual apb_interface.MASTER  master_vif;
  virtual apb_interface.MONITOR monitor_vif;

  // Constructor
  function new(virtual apb_interface.MASTER master_vif,
               virtual apb_interface.MONITOR monitor_vif,
               mailbox mon2scb);

    this.master_vif  = master_vif;
    this.monitor_vif = monitor_vif;
    this.mon2scb     = mon2scb;

    // Create Mailbox
    gen2drv = new();

    // Create Components
    gen = new(gen2drv);
    drv = new(master_vif, gen2drv);
    mon = new(monitor_vif, mon2scb);

  endfunction

  // Run Agent
  task run();

    fork
      gen.run();
      drv.run();
      mon.run();
    join_none

  endtask

endclass
