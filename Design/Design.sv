
`timescale 1ns / 1ps

module AMBA_APB (
    input         P_clk,
    input         P_rst,

    input  [31:0] P_addr,
    input         P_selx,
    input         P_enable,
    input         P_write,
    input  [31:0] P_wdata,

    output reg        P_ready,
    output reg        P_slverr,
    output reg [31:0] P_rdata
);

    // Memory declaration
    reg [31:0] mem [0:31];

    // State declaration
    parameter [1:0] idle   = 2'b00;
    parameter [1:0] setup  = 2'b01;
    parameter [1:0] access = 2'b10;

    reg [1:0] present_state;
    reg [1:0] next_state;

    //==================================================
    // STATE REGISTER
    //==================================================

    always @(posedge P_clk) begin
        if (P_rst)
            present_state <= idle;
        else
            present_state <= next_state;
    end

    //==================================================
    // NEXT STATE LOGIC
    //==================================================

    always @(*) begin

        next_state = present_state;

        case (present_state)

            idle: begin
                if (P_selx && !P_enable)
                    next_state = setup;
                else
                    next_state = idle;
            end

            setup: begin
                if (!P_selx)
                    next_state = idle;
                else if (P_enable)
                    next_state = access;
                else
                    next_state = setup;
            end

            access: begin
                if (!P_selx)
                    next_state = idle;
                else if (P_ready)
                    next_state = idle;
                else
                    next_state = access;
            end

            default: begin
                next_state = idle;
            end

        endcase

    end

    //==================================================
    // APB RESPONSE LOGIC
    //==================================================

    always @(*) begin

    P_ready  = 1'b0;
    P_slverr = 1'b0;
    P_rdata  = 32'd0;

    if ((present_state == access) &&
        P_selx && P_enable) begin

        P_ready = 1'b1;

        if (P_addr >= 32) begin
            P_slverr = 1'b1;
        end
        else begin
            P_slverr = 1'b0;
        end

    end

    // Keep read data visible whenever a valid
    // read address is selected
    if (P_selx && !P_write && (P_addr < 32))
        P_rdata = mem[P_addr];

end

    //==================================================
    // MEMORY WRITE OPERATION
    //==================================================

    always @(posedge P_clk) begin

        if (!P_rst &&
            (present_state == access) &&
            P_selx &&
            P_enable &&
            P_write &&
            P_ready &&
            !P_slverr) begin

            mem[P_addr] <= P_wdata;

        end

    end

endmodule
