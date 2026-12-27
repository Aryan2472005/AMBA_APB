
class monitor;

  virtual apb_interface.MONITOR vif;
  mailbox mon2scb;

  // Constructor
  function new(virtual apb_interface.MONITOR vif,
               mailbox mon2scb);

    this.vif = vif;
    this.mon2scb = mon2scb;

  endfunction

  // Monitor APB transactions
  task run();

    apb_transaction trans;

    forever begin

      @(vif.monitor_cb);

      // Ignore transactions during reset
      if (!vif.monitor_cb.PRESETn)
        continue;

      // Check completed APB access
      if (vif.monitor_cb.PSEL &&
          vif.monitor_cb.PENABLE &&
          vif.monitor_cb.PREADY) begin

        trans = new();

        trans.PADDR  = vif.monitor_cb.PADDR;
        trans.PWRITE = vif.monitor_cb.PWRITE;
        trans.PWDATA = vif.monitor_cb.PWDATA;
        trans.PREADY = vif.monitor_cb.PREADY;
        trans.PSLVERR = vif.monitor_cb.PSLVERR;

        if (!vif.monitor_cb.PWRITE)
          trans.PRDATA = vif.monitor_cb.PRDATA;

        $display("\n[MONITOR] Transaction Captured");
        trans.display("MONITOR");

        mon2scb.put(trans);

      end

    end

  endtask

endclass
