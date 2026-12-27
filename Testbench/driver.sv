class driver;

  virtual apb_interface.MASTER vif;
  mailbox gen2drv;

  // Constructor
  function new(virtual apb_interface.MASTER vif,
               mailbox gen2drv);

    this.vif = vif;
    this.gen2drv = gen2drv;

  endfunction

  // Drive APB transactions
  task run();

    apb_transaction trans;

    // Initialize master signals
    vif.master_cb.PSEL    <= 1'b0;
    vif.master_cb.PENABLE <= 1'b0;
    vif.master_cb.PADDR   <= '0;
    vif.master_cb.PWRITE  <= 1'b0;
    vif.master_cb.PWDATA  <= '0;

    forever begin

      gen2drv.get(trans);

      // Wait until reset is released
      do begin
        @(vif.master_cb);
      end while (vif.PRESETn !== 1'b1);

      // -----------------------------
      // APB SETUP PHASE
      // -----------------------------

      vif.master_cb.PSEL    <= 1'b1;
      vif.master_cb.PENABLE <= 1'b0;
      vif.master_cb.PADDR   <= trans.PADDR;
      vif.master_cb.PWRITE  <= trans.PWRITE;
      vif.master_cb.PWDATA  <= trans.PWDATA;

      // -----------------------------
      // APB ACCESS PHASE
      // -----------------------------

      @(vif.master_cb);

      vif.master_cb.PENABLE <= 1'b1;

      // Wait for PREADY
      do begin
        @(vif.master_cb);
      end while (vif.master_cb.PREADY !== 1'b1);

      // Capture response
      trans.PREADY  = vif.master_cb.PREADY;
      trans.PSLVERR = vif.master_cb.PSLVERR;

      if (!trans.PWRITE)
        trans.PRDATA = vif.master_cb.PRDATA;

      // -----------------------------
      // END OF TRANSACTION
      // -----------------------------

      vif.master_cb.PSEL    <= 1'b0;
      vif.master_cb.PENABLE <= 1'b0;

      $display("\n[DRIVER] Transaction Completed");
      trans.display("DRIVER");

    end

  endtask

endclass
