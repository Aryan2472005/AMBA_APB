interface apb_interface(input logic PCLK);

    // APB Global Signals
    logic PRESETn;

    // APB Master to Slave Signals
    logic [31:0] PADDR;
    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [31:0] PWDATA;

    // APB Slave to Master Signals
    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;


    //==================================================
    // MASTER CLOCKING BLOCK
    //==================================================

    clocking master_cb @(posedge PCLK);

        default input #1step output #1step;

        output PADDR;
        output PSEL;
        output PENABLE;
        output PWRITE;
        output PWDATA;

        input PRDATA;
        input PREADY;
        input PSLVERR;

    endclocking


    //==================================================
    // MONITOR CLOCKING BLOCK
    //==================================================

    clocking monitor_cb @(posedge PCLK);

        default input #1step;

        input PRESETn;

        input PADDR;
        input PSEL;
        input PENABLE;
        input PWRITE;
        input PWDATA;

        input PRDATA;
        input PREADY;
        input PSLVERR;

    endclocking


    //==================================================
    // MODPORT DECLARATION
    //==================================================

    // MASTER MODPORT
    modport MASTER (
        clocking master_cb,
        input PRESETn
    );

    // MONITOR MODPORT
    modport MONITOR (
        clocking monitor_cb
    );

endinterface
