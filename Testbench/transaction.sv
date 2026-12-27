class apb_transaction;

// APB Transaction Signals
    rand bit [31:0] PADDR;
    rand bit        PWRITE;
    rand bit [31:0] PWDATA;

// Response Signals
    bit [31:0] PRDATA;
    bit        PREADY;
    bit        PSLVERR;

// Address constraint
    // Valid range: 0 to 28
    // Invalid range: 32 to 36
    constraint addr_c {
        PADDR inside {[0:36]};
        PADDR[1:0] == 2'b00;
    }

// Equal probability of read and write
    constraint rw_c {
        PWRITE dist {0 := 50, 1 := 50};
    }

// Display transaction
    function void display(string name = "APB_TRANSACTION");

$display("-----------------------------------");
        $display("%s", name);
        $display("Address    = %0d", PADDR);
        $display("Write      = %0b", PWRITE);
        $display("Write Data = %0h", PWDATA);
        $display("Read Data  = %0h", PRDATA);
        $display("Ready      = %0b", PREADY);
        $display("Slave Error= %0b", PSLVERR);
        $display("-----------------------------------");

    endfunction

endclass