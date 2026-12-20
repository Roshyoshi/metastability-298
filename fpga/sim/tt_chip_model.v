`timescale 1ns / 1ps
`default_nettype none

// The submitted tile (commit cd91b39, 6 Dec 2026), at the level the harness
// sees it: the real controller (compact_control.v on the cell models) and a
// behavioral front end.
//
//   DUT1-4: data ui[6], early clock from ui[5] through two buffers
//           (EARLY_DLY), tau by {uio[6], ui[3]}.
//   bank:   data uio[0], early clock from ui[5], tau by {ui[2], ui[1]};
//           input 11 is N4, which follows its data only while N4_ON (ua[0]
//           powered) and is a constant 0 otherwise.
//   ui[7] chooses which pair (output, early sample) the controller reads.
//   uio[4] monitors the capture edge, uio[5] the early clock from ui[5].
//
// The flip-flop model: if data last changed dt before capture and dt < T0,
// the output takes TCQ + tau * ln(T0 / dt) to settle on the new value,
// otherwise TCQ. With data edges at random times this gives an event rate
// proportional to exp(-(d - TCQ) / tau) once d > TCQ, and every trial in
// which data changed counts when d < TCQ.

module ff_model #(
    parameter real TCQ = 2.0,
    parameter real T0  = 20.0
) (
    input  wire clk,
    input  wire d,
    input  real tau,
    output reg  q
);
    real t_data = -1.0e9;
    real dt;
    real t_settle;

    initial q = 1'b0;

    always @(d)
        t_data = $realtime;

    always @(posedge clk) begin
        dt       = $realtime - t_data;
        t_settle = TCQ;
        if (dt < T0)
            t_settle = TCQ + tau * $ln(T0 / (dt + 1.0e-4));
        q <= #(t_settle) d;
    end
endmodule

module tt_chip_model #(
    parameter integer WIDTH  = 16,
    parameter real CAP_DLY   = 0.5,  // capture -> capture_local
    parameter real BANK_ADV  = 0.3,  // bank capture this much before DUT1-4
    parameter real EARLY_DLY = 0.27, // ui[5] -> early observer clocks
    parameter integer N4_ON  = 1,    // ua[0] powered
    parameter real MON_DLY   = 0.4,  // net -> monitor pin
    parameter real TCQ       = 2.0,  // DUT clock-to-Q, settled case
    parameter real T0        = 20.0, // dt below which the DUT is slow
    parameter real TAU0      = 1.0   // tau of input 0; input n: TAU0*(1+n/4)
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] ui_in,
    input  wire [7:0] uio_in,
    output wire [7:0] uo_out,
    output wire [7:0] uio_out
);
    wire capture;
    wire capture_local;
    wire bank_cap;
    wire early_clk;
    wire bank_obs_clk;
    wire main_q;
    wire bank_q;
    reg  early_q      = 1'b0;
    reg  bank_early_q = 1'b0;

    wire bank_en = ui_in[7];

    compact_control #(.WIDTH(WIDTH)) controller (
        .clk20       (clk),
        .rst_n       (rst_n),
        .ena         (1'b1),
        .start       (ui_in[4]),
        .q_selected  (bank_en ? bank_q : main_q),
        .early_e     (bank_en ? bank_early_q : early_q),
        .byte_sel    (ui_in[0]),
        .capture     (capture),
        .busy        (uio_out[1]),
        .done        (uio_out[2]),
        .fault       (uio_out[3]),
        .result_byte (uo_out),
        .result_k    ()
    );

    assign #(CAP_DLY)            capture_local = capture;
    assign #(CAP_DLY - BANK_ADV) bank_cap      = capture;
    assign #(EARLY_DLY)          early_clk     = ui_in[5];
    assign #(EARLY_DLY)          bank_obs_clk  = ui_in[5];

    wire [1:0] main_sel = {uio_in[6], ui_in[3]};
    wire [1:0] bank_sel = {ui_in[2], ui_in[1]};
    real main_tau;
    real bank_tau;
    always @* main_tau = TAU0 * (1.0 + main_sel / 4.0);
    always @* bank_tau = TAU0 * (1.0 + bank_sel / 4.0);

    wire bank_raw;

    ff_model #(.TCQ(TCQ), .T0(T0)) main_ff (
        .clk (capture_local), .d (ui_in[6]), .tau (main_tau), .q (main_q)
    );
    ff_model #(.TCQ(TCQ), .T0(T0)) bank_ff (
        .clk (bank_cap), .d (uio_in[0]), .tau (bank_tau), .q (bank_raw)
    );

    assign bank_q = (bank_sel == 2'd3 && N4_ON == 0) ? 1'b0 : bank_raw;

    always @(posedge early_clk)
        early_q <= #1 main_q;
    always @(posedge bank_obs_clk)
        bank_early_q <= #1 bank_q;

    assign #(MON_DLY) uio_out[4] = capture_local;
    assign #(MON_DLY) uio_out[5] = early_clk;
    assign uio_out[0] = 1'b0;
    assign uio_out[7:6] = 2'b00;
endmodule

`default_nettype wire
