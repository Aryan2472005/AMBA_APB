class scoreboard;

// Mailbox
    mailbox mon2scb;

    bit [31:0] ref_mem [0:31];


    bit mem_valid [0:31];

    int transaction_count;
    int pass_count;
    int error_count;

    function new(mailbox mon2scb);

        this.mon2scb = mon2scb;

transaction_count = 0;
        pass_count        = 0;
        error_count       = 0;

foreach (mem_valid[i])
            mem_valid[i] = 1'b0;

    endfunction

    task run();

        apb_transaction trans;

bit expected_error;
        int mem_addr;

        forever begin

            mon2scb.get(trans);

            transaction_count++;

            mem_addr = trans.PADDR;

            expected_error = (trans.PADDR >= 32);

$display("\n====================================");
            $display("[SCOREBOARD] CHECKING TRANSACTION");
            $display("Address = %0d", trans.PADDR);
            $display("====================================");

// Check PREADY
            if (trans.PREADY !== 1'b1) begin

$display("[ERROR] PREADY not asserted!");
                error_count++;

            end

// Check PSLVERR
            if (trans.PSLVERR !== expected_error) begin

$display("[ERROR] PSLVERR mismatch!");
                $display("Expected = %0b", expected_error);
                $display("Actual   = %0b", trans.PSLVERR);

                error_count++;

            end

// Invalid address
            else if (expected_error) begin

                $display("[PASS] Invalid address detected!");

                pass_count++;

            end

// Valid address
            else begin

// WRITE
                if (trans.PWRITE) begin

ref_mem[mem_addr] = trans.PWDATA;
                    mem_valid[mem_addr] = 1'b1;

$display("[PASS] WRITE transaction verified");
                    $display("Expected Write Data = %0h",
                             ref_mem[mem_addr]);

                    pass_count++;

                end

// READ
                else begin

                    if (mem_valid[mem_addr]) begin

                        if (trans.PRDATA === ref_mem[mem_addr]) begin

$display("[PASS] READ data matched");
                            $display("Expected = %0h",
                                     ref_mem[mem_addr]);
                            $display("Actual   = %0h",
                                     trans.PRDATA);

                            pass_count++;

end
                        else begin

$display("[ERROR] READ data mismatch!");
                            $display("Expected = %0h",
                                     ref_mem[mem_addr]);
                            $display("Actual   = %0h",
                                     trans.PRDATA);

                            error_count++;

                        end

end
                    else begin

$display("[INFO] Memory location not initialized");
                        $display("[INFO] Read comparison skipped");

                    end

                end

            end

$display("------------------------------------");
            $display("TRANSACTIONS = %0d", transaction_count);
            $display("PASS COUNT   = %0d", pass_count);
            $display("ERROR COUNT  = %0d", error_count);
            $display("------------------------------------");

        end

    endtask


    function void report();

$display("\n====================================");
        $display("       APB SCOREBOARD REPORT");
        $display("====================================");

$display("TRANSACTIONS = %0d", transaction_count);
        $display("PASS COUNT   = %0d", pass_count);
        $display("ERROR COUNT  = %0d", error_count);

if (error_count == 0)
            $display("RESULT = TEST PASSED");
        else
            $display("RESULT = TEST FAILED");

        $display("====================================");

    endfunction

endclass