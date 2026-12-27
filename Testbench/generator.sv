class generator;

  apb_transaction trans;
  mailbox gen2drv;

  // Constructor
  function new(mailbox gen2drv);
    this.gen2drv = gen2drv;
  endfunction

  // Generate transactions
  task run();

    repeat (10) begin

      trans = new();

      if (!trans.randomize())
        $display("[GENERATOR] Randomization failed!");

      $display("\n[GENERATOR] Generated Transaction");
      trans.display("GENERATOR");

      gen2drv.put(trans);

    end

  endtask

endclass
