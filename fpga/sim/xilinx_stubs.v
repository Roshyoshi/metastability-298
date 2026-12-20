`timescale 1ns / 1ps
`default_nettype none

// Behavioral stand-ins for the three Xilinx primitives the harness uses,
// enough for iverilog. Not models of the silicon.

module BUFG (
    input  wire I,
    output wire O
);
    assign O = I;
endmodule

// SAME_EDGE ODDR: D1 and D2 are taken on the rising edge of C; Q shows the
// D1 sample while C is high and the D2 sample while C is low. With D1 = 1,
// D2 = 0 it forwards C; with D1 = D2 it is an output register.
module ODDR #(
    parameter DDR_CLK_EDGE = "SAME_EDGE",
    parameter INIT         = 1'b0,
    parameter SRTYPE       = "SYNC"
) (
    output wire Q,
    input  wire C,
    input  wire CE,
    input  wire D1,
    input  wire D2,
    input  wire R,
    input  wire S
);
    reg q1 = INIT;
    reg q2 = INIT;
    always @(posedge C) begin
        q1 <= D1;
        q2 <= D2;
    end
    assign Q = C ? q1 : q2;
endmodule

// CLKOUT0 and CLKOUT1 from the divider settings. CLKOUT1 starts INIT_SLOT
// CLKOUT0 periods late, which stands in for the unknown trial slot (with
// the divide by four in fabric, a late start leaves the divider that many
// edges behind). Each
// PSEN moves later CLKOUT1 edges by one VCO period / 56.
module MMCME2_ADV #(
    parameter BANDWIDTH           = "OPTIMIZED",
    parameter COMPENSATION        = "INTERNAL",
    parameter integer DIVCLK_DIVIDE = 1,
    parameter real CLKFBOUT_MULT_F  = 6.0,
    parameter real CLKIN1_PERIOD    = 10.0,
    parameter real CLKOUT0_DIVIDE_F = 30.0,
    parameter integer CLKOUT1_DIVIDE = 120,
    parameter CLKOUT1_USE_FINE_PS = "TRUE",
    parameter integer INIT_SLOT   = 0
) (
    input  wire        CLKIN1,
    input  wire        CLKIN2,
    input  wire        CLKINSEL,
    input  wire        CLKFBIN,
    output wire        CLKFBOUT,
    output reg         CLKOUT0,
    output reg         CLKOUT1,
    input  wire        PSCLK,
    input  wire        PSEN,
    input  wire        PSINCDEC,
    output reg         PSDONE,
    output reg         LOCKED,
    input  wire        RST,
    input  wire        PWRDWN,
    input  wire [6:0]  DADDR,
    input  wire        DCLK,
    input  wire        DEN,
    input  wire [15:0] DI,
    input  wire        DWE
);
    real t_vco   = CLKIN1_PERIOD * DIVCLK_DIVIDE / CLKFBOUT_MULT_F;
    real t0      = CLKIN1_PERIOD * DIVCLK_DIVIDE / CLKFBOUT_MULT_F
                   * CLKOUT0_DIVIDE_F;
    real t1      = CLKIN1_PERIOD * DIVCLK_DIVIDE / CLKFBOUT_MULT_F
                   * CLKOUT1_DIVIDE;
    real step    = CLKIN1_PERIOD * DIVCLK_DIVIDE / CLKFBOUT_MULT_F / 56.0;
    real pending = 0.0; // total fine shift so far, ns
    real wait_ns;
    integer ps_count = 0;

    assign CLKFBOUT = 1'b0;

    initial begin
        CLKOUT0 = 1'b0;
        CLKOUT1 = 1'b0;
        PSDONE  = 1'b0;
        LOCKED  = 1'b0;
        #1000 LOCKED = 1'b1;
    end

    initial begin
        wait (LOCKED);
        forever begin
            CLKOUT0 = 1'b1;
            #(t0 / 2.0);
            CLKOUT0 = 1'b0;
            #(t0 / 2.0);
        end
    end

    // Edges are scheduled at absolute times, so rounding each delay to the
    // simulator's 1 ps does not add up over thousands of steps.
    real    t_start;
    integer half = 0;
    initial begin
        wait (LOCKED);
        t_start = $realtime + INIT_SLOT * t0;
        forever begin
            wait_ns = t_start + half * t1 / 2.0 + pending - $realtime;
            if (wait_ns > 0.0)
                #(wait_ns);
            CLKOUT1 = ~CLKOUT1;
            half    = half + 1;
        end
    end

    always @(posedge PSCLK) begin
        PSDONE <= 1'b0;
        if (ps_count > 0) begin
            ps_count <= ps_count - 1;
            if (ps_count == 1)
                PSDONE <= 1'b1;
        end else if (PSEN) begin
            pending   = pending + (PSINCDEC ? step : -step);
            ps_count <= 12;
        end
    end
endmodule

`default_nettype wire
