`timescale 1ns / 1ps
`default_nettype none

// End-to-end check of the FPGA harness against tt_chip_model: the harness
// must align the early clock to the capture slot, then sweep and print K.
// The UART output goes to stdout.
//
//   iverilog -g2012 -Wall -s tb_harness -o build/fpga/tb.vvp \
//     fpga/rtl/*.v fpga/sim/*.v src/gf180/compact_control.v \
//     test/models/gf180_cells.v
//   vvp build/fpga/tb.vvp      (add -Ptb_harness.INIT_SLOT=n to iverilog)
//
// The model's tau is 1 ns, far above silicon, so a short block shows the
// slope; the harness does not care what tau is.

// BANK = 1 sweeps bank input SEL (N1-N4); BANK = 0 sweeps DUT SEL. In the
// submitted chip both take their early clock from ui[5], so K must fall
// with the position in both cases. One step is 14.88 ps.
module tb_harness #(
    parameter integer INIT_SLOT = 1,
    parameter integer BANK      = 1,
    parameter integer SEL       = 0
);
    localparam integer CLKS_PER_BIT = 8;
    localparam real    PIN          = 2.0; // each board + pad path, ns

    reg       clk100 = 1'b0;
    reg       btn    = 1'b0;
    reg [1:0] sw     = SEL;
    reg       sw_bank = BANK;
    reg       data   = 1'b0;


    always #5 clk100 = ~clk100;

    // Data with random edge times, unrelated to any harness clock, like the
    // free-running generator on the bench.
    always #(60.0 + ($urandom % 40_000) / 1000.0) data = ~data;

    wire       uart;
    wire [3:0] led;
    wire       tt_clk, tt_rst_n, tt_early, tt_byte_sel, tt_start;
    wire [1:0] tt_dut_sel;
    wire [1:0] tt_bank_sel;
    wire       tt_bank_en;
    wire [7:0] uo;
    wire [7:0] uio_out;

    tt_harness_top #(
        .CLKS_PER_BIT  (CLKS_PER_BIT),
        .DEBOUNCE      (20),
        .RESET_CYCLES  (100),
        .SETTLE_CYCLES (2_000),
        .READ_CYCLES   (50),
        .BLOCK_TIMEOUT (100_000),
        .SWEEP_LO      (0),
        .SWEEP_HI      (600),
        .SWEEP_INC     (20)
    ) harness (
        .clk100       (clk100),
        .btn_sweep    (btn),
        .sw_dut       (sw),
        .sw_bank      (sw_bank),
        .uart_tx      (uart),
        .led          (led),
        .tt_clk       (tt_clk),
        .tt_rst_n     (tt_rst_n),
        .tt_early     (tt_early),
        .tt_byte_sel  (tt_byte_sel),
        .tt_start     (tt_start),
        .tt_dut_sel   (tt_dut_sel),
        .tt_bank_sel  (tt_bank_sel),
        .tt_bank_en   (tt_bank_en),
        .tt_k_byte    (uo),
        .tt_done      (uio_out[2]),
        .tt_fault     (uio_out[3]),
        .tt_cap_mon   (uio_out[4])
    );

    // Pin paths. clk and early see the same delay here; on the board they
    // will not, and the difference lands in d0.
    wire chip_clk, chip_rst_n, chip_early;
    wire [7:0] chip_uo;
    wire [7:0] chip_uio_out;
    assign #(PIN) chip_clk     = tt_clk;
    assign #(PIN) chip_rst_n   = tt_rst_n;
    assign #(PIN) chip_early   = tt_early;
    assign #(PIN) uo           = chip_uo;
    assign #(PIN) uio_out      = chip_uio_out;

    // Selects and start change only between blocks; no pin delay needed.
    wire [7:0] ui = {tt_bank_en, data, chip_early, tt_start, tt_dut_sel[0],
                     tt_bank_sel, tt_byte_sel};
    wire [7:0] uio_in = {1'b0, tt_dut_sel[1], 5'd0, data};

    tt_chip_model #(.WIDTH(10)) chip (
        .clk     (chip_clk),
        .rst_n   (chip_rst_n),
        .ui_in   (ui),
        .uio_in  (uio_in),
        .uo_out  (chip_uo),
        .uio_out (chip_uio_out)
    );

    // Where the early clock starts relative to the 20 MHz clock, in slots.
    defparam harness.mmcm.INIT_SLOT = INIT_SLOT;

    // UART receiver.
    localparam real BIT = CLKS_PER_BIT * 10.0;
    reg [7:0] ch;
    integer   i;
    initial begin
        forever begin
            @(negedge uart);
            #(BIT * 1.5);
            for (i = 0; i < 8; i = i + 1) begin
                ch[i] = uart;
                #(BIT);
            end
            $write("%c", ch);
        end
    end

    initial begin
        wait (led[1] || led[3]);
        if (led[3])
            $fatal(1, "alignment failed at %0t", $realtime);
        #10_000;
        btn = 1'b1;
        #2_000;
        btn = 1'b0;
        wait (led[2]);
        wait (!led[2]);
        #10_000;
        if (led[3])
            $fatal(1, "error during sweep");
        $finish;
    end

    initial begin
        #40_000_000;
        $fatal(1, "timeout");
    end
endmodule

`default_nettype wire
