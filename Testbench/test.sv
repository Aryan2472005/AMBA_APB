class test;

  // Environment Handle
  environment env;

  // Constructor
  function new(virtual apb_interface.MASTER master_vif,
               virtual apb_interface.MONITOR monitor_vif);

    // Create Environment
    env = new(master_vif, monitor_vif);

  endfunction


  // Run Test
  task run();

    $display("\n====================================");
    $display("       APB TEST STARTED             ");
    $display("====================================");

    // Start Environment
    env.run();

    // Wait until all 10 transactions are checked
    wait(env.scb.transaction_count == 10);

    // Small reporting delay is not required:
    // transaction_count is updated by scoreboard
    // after each transaction has been processed.

    $display("\n====================================");
    $display("       APB TEST COMPLETED           ");
    $display("====================================");

    // Print Scoreboard Report
    env.report();

    // End Simulation
    $finish;

  endtask

endclass
