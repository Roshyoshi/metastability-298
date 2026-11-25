`timescale 1ns / 1ps
`default_nettype none

// FPGA harness for the metastability characterizer on Tiny Tapeout.
//
// It drives the bank's early clock (ui[5], bank_early_clock). DUT1 to DUT4
// still take their early sample from the ua[0] delay line, so with sw_bank
// low a sweep runs blocks on them at whatever ua[0] holds, and K should not
// depend on the position.
//
// The FPGA owns both clocks that d depends on. One MMCM makes the chip's
// 20 MHz clock and a 5 MHz early-sample clock. The chip captures on one
// 20 MHz edge in four (one 200 ns trial), so the early clock has exactly one
// rising edge per trial, and the MMCM's fine phase shift on it sets d.
//
// After lock:
//   1. Reset the chip, let it run trials.
//   2. Read which 50 ns slot the capture and the early clock each sit in:
//      the capture from the chip's monitor pin uio[4], the early clock from
//      the FPGA's own copy (slot_probe).
//   3. Shift the early clock by whole slots (1680 fine steps each) until
//      both sit in the same slot, and measure again to check. That position
//      is step 0.
// A button press then sweeps the fine phase from SWEEP_LO to SWEEP_HI, runs
// one block per point and prints one line per point on the UART.
//
// One fine step is 1/56 of the VCO period: 1 / (600 MHz * 56) = 29.76 ps.
// d = step * 29.76 ps + d0, where d0 is the fixed skew of the two pin paths.
// The slope of ln(K) against d, which is -1/tau, does not depend on d0.
//
// UART lines, 115200 8N1:
//   # A n      aligned after moving the early clock n slots
//   # E n      alignment failed, slots still differ by n (or ? on timeout)
//   # D n      sweep starts; n = {sw_bank, sw_dut}: 0-3 DUT1-4, 4-6 N1-N3,
//              7 the bank's constant 0
//   PPPP KKKK F  position (hex, signed), K (hex), fault (0/1)
//   # T 0      a block timed out; sweep aborted
//   # Z 0      sweep finished

module tt_harness_top #(
    parameter integer CLKS_PER_BIT  = 868,        // 100 MHz / 115200 baud
    parameter integer DEBOUNCE      = 2_000_000,  // 20 ms
    parameter integer RESET_CYCLES  = 1_000,      // 10 us
    parameter integer SETTLE_CYCLES = 5_000,      // 50 us, 250 trials
    parameter integer READ_CYCLES   = 200,        // 2 us per result byte
    parameter integer BLOCK_TIMEOUT = 10_000_000, // 100 ms; a block is 13.1 ms
    parameter integer SLOT_STEPS    = 1680,       // 50 ns / 29.76 ps
    // K starts to fall 2.7 to 3.7 ns after the clock edge at the pins
    // (docs/info.md, bank timing, typical corner), plus the board skew.
    parameter integer SWEEP_LO      = -50,        // -1.5 ns
    parameter integer SWEEP_HI      = 250,        // +7.4 ns
    parameter integer SWEEP_INC     = 1           // 29.8 ps
) (
    input  wire       clk100,
    input  wire       btn_sweep,
    input  wire [1:0] sw_dut,      // DUT, or bank input with sw_bank
    input  wire       sw_bank,
    output wire       uart_tx,
    output wire [3:0] led,         // locked, aligned, sweeping, error

    // To and from the Tiny Tapeout chip.
    output wire       tt_clk,      // clk
    output wire       tt_rst_n,    // rst_n
    output wire       tt_early,    // ui[5]  bank_early_clock
    output reg        tt_byte_sel, // ui[0]
    output reg        tt_start,    // ui[4]
    output reg  [1:0] tt_dut_sel,  // {uio[6], ui[3]}
    output reg  [1:0] tt_bank_sel, // {ui[2], ui[1]}
    output reg        tt_bank_en,  // ui[7]
    input  wire [7:0] tt_k_byte,   // uo[7:0]
    input  wire       tt_done,     // uio[2]
    input  wire       tt_fault,    // uio[3]
    input  wire       tt_cap_mon   // uio[4]
);
    // The bank's data (uio[0]) and DUT1-4's data (ui[6]) come from a source
    // with its own time base, not from here: anything the FPGA makes is
    // locked to clk20.

    initial begin
        tt_dut_sel  = 2'd0;
        tt_bank_sel = 2'd3; // the bank's constant 0
        tt_bank_en  = 1'b0;
    end
    // ------------------------------------------------------------ clocks
    wire clk;
    wire clkfb;
    wire clk20_mmcm;
    wire clk5_mmcm;
    wire clk20;
    wire clk5;
    wire locked;
    wire psen;
    wire psincdec;
    wire psdone;

    BUFG clk100_bufg (.I(clk100), .O(clk));

    // VCO = 100 MHz * 6 = 600 MHz. CLKOUT0 = 600 / 30 = 20 MHz, CLKOUT1 =
    // 600 / 120 = 5 MHz. Only CLKOUT1 is phase shifted. The step is 1/56 of
    // the VCO period, so a faster VCO would step finer, but CLKOUT1 divides
    // by at most 128 and 5 MHz needs VCO <= 640 MHz.
    // SPONGE: N1 and N2 have tau of 20 to 66 ps; docs/info.md asks for
    //         steps of about 15 ps. That needs VCO = 1200 MHz, a phase-
    //         shifted 20 MHz on CLKOUT1 and the divide by 4 in fabric.
    MMCME2_ADV #(
        .BANDWIDTH           ("OPTIMIZED"),
        .COMPENSATION        ("INTERNAL"),
        .DIVCLK_DIVIDE       (1),
        .CLKFBOUT_MULT_F     (6.0),
        .CLKIN1_PERIOD       (10.0),
        .CLKOUT0_DIVIDE_F    (30.0),
        .CLKOUT1_DIVIDE      (120),
        .CLKOUT1_USE_FINE_PS ("TRUE")
    ) mmcm (
        .CLKIN1   (clk100),
        .CLKIN2   (1'b0),
        .CLKINSEL (1'b1),
        .CLKFBIN  (clkfb),
        .CLKFBOUT (clkfb),
        .CLKOUT0  (clk20_mmcm),
        .CLKOUT1  (clk5_mmcm),
        .PSCLK    (clk),
        .PSEN     (psen),
        .PSINCDEC (psincdec),
        .PSDONE   (psdone),
        .LOCKED   (locked),
        .RST      (1'b0),
        .PWRDWN   (1'b0),
        .DADDR    (7'd0),
        .DCLK     (1'b0),
        .DEN      (1'b0),
        .DI       (16'd0),
        .DWE      (1'b0)
    );

    BUFG clk20_bufg (.I(clk20_mmcm), .O(clk20));
    BUFG clk5_bufg  (.I(clk5_mmcm),  .O(clk5));

    // Both clocks leave through the same kind of output register, so their
    // paths to the pins match. What remains is fixed and goes into d0.
    ODDR #(.DDR_CLK_EDGE("SAME_EDGE"), .INIT(1'b0), .SRTYPE("SYNC")) clk20_fwd (
        .Q(tt_clk), .C(clk20), .CE(1'b1), .D1(1'b1), .D2(1'b0), .R(1'b0),
        .S(1'b0)
    );
    ODDR #(.DDR_CLK_EDGE("SAME_EDGE"), .INIT(1'b0), .SRTYPE("SYNC")) clk5_fwd (
        .Q(tt_early), .C(clk5), .CE(1'b1), .D1(1'b1), .D2(1'b0), .R(1'b0),
        .S(1'b0)
    );

    // ------------------------------------------------------------ chip reset
    // b_ff on the chip has an asynchronous reset. Releasing it near a clk
    // edge would violate its recovery time, so rst_n changes only on the
    // falling edge of clk20, 25 ns from either rising edge.
    reg chip_rst_req = 1'b1;
    (* ASYNC_REG = "TRUE" *) reg [1:0] rst_sync = 2'b00;
    (* IOB = "TRUE" *) reg rst_n_q = 1'b0;

    always @(negedge clk20) begin
        rst_sync <= {rst_sync[0], ~chip_rst_req};
        rst_n_q  <= rst_sync[1];
    end

    assign tt_rst_n = rst_n_q;

    // ------------------------------------------------------------ slot probe
    wire [1:0] slot_diff;
    wire       slot_stable;

    slot_probe probe (
        .clk20     (clk20),
        .cap_mon   (tt_cap_mon),
        .early_ref (clk5),
        .diff      (slot_diff),
        .stable    (slot_stable)
    );

    // ------------------------------------------------------------ inputs
    // Everything from the chip, the probe, the MMCM and the switches is
    // asynchronous to clk. Each bit is synchronized on its own. The buses
    // (K byte, slot diff) are read only after they have been still for far
    // longer than two clk cycles, and the slot diff is read twice.
    (* ASYNC_REG = "TRUE" *) reg [16:0] in_s1 = 17'd0;
    (* ASYNC_REG = "TRUE" *) reg [16:0] in_s2 = 17'd0;

    always @(posedge clk) begin
        in_s1 <= {sw_bank, sw_dut, locked, slot_stable, slot_diff, tt_fault,
                  tt_done, tt_k_byte};
        in_s2 <= in_s1;
    end

    wire [7:0] k_s      = in_s2[7:0];
    wire       done_s   = in_s2[8];
    wire       fault_s  = in_s2[9];
    wire [1:0] diff_s   = in_s2[11:10];
    wire       stable_s = in_s2[12];
    wire       locked_s = in_s2[13];
    wire [1:0] sw_s     = in_s2[15:14];
    wire       bank_s   = in_s2[16];

    // ------------------------------------------------------------ button
    (* ASYNC_REG = "TRUE" *) reg [1:0] btn_sync = 2'b00;
    reg        btn_db   = 1'b0;
    reg        btn_db_d = 1'b0;
    reg [31:0] db_count = 32'd0;

    always @(posedge clk) begin
        btn_sync <= {btn_sync[0], btn_sweep};
        if (btn_sync[1] == btn_db)
            db_count <= 32'd0;
        else if (db_count == DEBOUNCE) begin
            btn_db   <= btn_sync[1];
            db_count <= 32'd0;
        end else
            db_count <= db_count + 32'd1;
        btn_db_d <= btn_db;
    end

    wire btn_press = btn_db & ~btn_db_d;

    // ------------------------------------------------------------ phase
    reg signed [15:0] ps_target = 16'sd0;
    reg               set_origin = 1'b0;
    wire signed [15:0] ps_pos;
    wire              ps_busy;

    phase_stepper stepper (
        .clk        (clk),
        .rst        (~locked_s),
        .target     (ps_target),
        .set_origin (set_origin),
        .pos        (ps_pos),
        .busy       (ps_busy),
        .psen       (psen),
        .psincdec   (psincdec),
        .psdone     (psdone)
    );

    // ------------------------------------------------------------ UART
    reg       tx_start = 1'b0;
    reg [7:0] tx_data  = 8'd0;
    wire      tx_busy;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uart (
        .clk   (clk),
        .start (tx_start),
        .data  (tx_data),
        .busy  (tx_busy),
        .tx    (uart_tx)
    );

    function [7:0] hex;
        input [3:0] n;
        hex = (n < 4'd10) ? 8'h30 + {4'd0, n} : 8'h37 + {4'd0, n};
    endfunction

    reg [7:0] line [0:15];
    reg [3:0] line_len = 4'd0;
    reg [3:0] line_idx = 4'd0;

    // "# <code> <digit>\r\n"
    task msg;
        input [7:0] code;
        input [7:0] digit;
        begin
            line[0]  <= "#";
            line[1]  <= " ";
            line[2]  <= code;
            line[3]  <= " ";
            line[4]  <= digit;
            line[5]  <= 8'h0d;
            line[6]  <= 8'h0a;
            line_len <= 4'd7;
            line_idx <= 4'd0;
        end
    endtask

    // ------------------------------------------------------------ sequencer
    localparam [3:0] S_LOCK     = 4'd0,
                     S_RESET    = 4'd1,
                     S_SETTLE   = 4'd2,
                     S_MEASURE  = 4'd3,
                     S_MOVE     = 4'd4,
                     S_IDLE     = 4'd5,
                     S_SET      = 4'd6,
                     S_SETWAIT  = 4'd7,
                     S_WAITDONE = 4'd8,
                     S_READLO   = 4'd9,
                     S_READHI   = 4'd10,
                     S_WAITCLR  = 4'd11,
                     S_NEXT     = 4'd12,
                     S_PRINT    = 4'd13,
                     S_ERROR    = 4'd14;

    reg [3:0]         state       = S_LOCK;
    reg [3:0]         after_print = S_LOCK;
    reg [31:0]        timer       = 32'd0;
    reg               verifying   = 1'b0;
    reg               seen        = 1'b0;
    reg [1:0]         diff_seen   = 2'd0;
    reg [1:0]         moved       = 2'd0;
    reg signed [15:0] pos_cmd     = 16'sd0;
    reg [7:0]         k_lo        = 8'd0;
    reg [7:0]         k_hi        = 8'd0;
    reg               fault_q     = 1'b0;
    reg               aligned     = 1'b0;
    reg               sweeping    = 1'b0;
    reg               failed      = 1'b0;

    always @(posedge clk) begin
        set_origin <= 1'b0;
        if (timer != 32'd0)
            timer <= timer - 32'd1;

        if (!locked_s) begin
            state        <= S_LOCK;
            chip_rst_req <= 1'b1;
            tt_start     <= 1'b0;
            tt_byte_sel  <= 1'b0;
            tx_start     <= 1'b0;
            ps_target    <= 16'sd0;
            aligned      <= 1'b0;
            sweeping     <= 1'b0;
        end else case (state)
        S_LOCK: begin
            chip_rst_req <= 1'b1;
            timer        <= RESET_CYCLES;
            state        <= S_RESET;
        end

        S_RESET: if (timer == 32'd0) begin
            chip_rst_req <= 1'b0;
            verifying    <= 1'b0;
            timer        <= SETTLE_CYCLES;
            state        <= S_SETTLE;
        end

        S_SETTLE: if (timer == 32'd0) begin
            seen  <= 1'b0;
            timer <= SETTLE_CYCLES;
            state <= S_MEASURE;
        end

        // Wait for the probe to agree with itself twice in a row, then
        // either move by the slot difference or, on the second pass, check
        // that the difference is now zero.
        S_MEASURE: if (timer == 32'd0) begin
            failed      <= 1'b1;
            msg("E", "?");
            after_print <= S_ERROR;
            state       <= S_PRINT;
        end else if (!stable_s) begin
            seen <= 1'b0;
        end else if (!seen || diff_s != diff_seen) begin
            seen      <= 1'b1;
            diff_seen <= diff_s;
        end else if (!verifying) begin
            ps_target <= diff_s * SLOT_STEPS;
            moved     <= diff_s;
            verifying <= 1'b1;
            timer     <= 32'd2;
            state     <= S_MOVE;
        end else if (diff_s == 2'd0) begin
            set_origin  <= 1'b1;
            ps_target   <= 16'sd0;
            aligned     <= 1'b1;
            msg("A", hex({2'd0, moved}));
            after_print <= S_IDLE;
            state       <= S_PRINT;
        end else begin
            failed      <= 1'b1;
            msg("E", hex({2'd0, diff_s}));
            after_print <= S_ERROR;
            state       <= S_PRINT;
        end

        S_MOVE: if (timer == 32'd0 && !ps_busy) begin
            timer <= SETTLE_CYCLES;
            state <= S_SETTLE;
        end

        S_IDLE: begin
            sweeping <= 1'b0;
            if (btn_press) begin
                // Selects change only between blocks, while start is low.
                tt_bank_en  <= bank_s;
                tt_bank_sel <= bank_s ? sw_s : 2'd3;
                tt_dut_sel  <= bank_s ? 2'd0 : sw_s;
                pos_cmd     <= SWEEP_LO;
                sweeping    <= 1'b1;
                msg("D", hex({1'b0, bank_s, sw_s}));
                after_print <= S_SET;
                state       <= S_PRINT;
            end
        end

        S_SET: begin
            ps_target <= pos_cmd;
            timer     <= 32'd2;
            state     <= S_SETWAIT;
        end

        // The early clock is still while the block runs: start only once
        // the stepper has reached the target.
        S_SETWAIT: if (timer == 32'd0 && !ps_busy) begin
            tt_start <= 1'b1;
            timer    <= BLOCK_TIMEOUT;
            state    <= S_WAITDONE;
        end

        S_WAITDONE: if (done_s) begin
            tt_byte_sel <= 1'b0;
            timer       <= READ_CYCLES;
            state       <= S_READLO;
        end else if (timer == 32'd0) begin
            tt_start    <= 1'b0;
            msg("T", "0");
            after_print <= S_IDLE;
            state       <= S_PRINT;
        end

        S_READLO: if (timer == 32'd0) begin
            k_lo        <= k_s;
            tt_byte_sel <= 1'b1;
            timer       <= READ_CYCLES;
            state       <= S_READHI;
        end

        // fault is cleared with the result, so read it before start falls.
        S_READHI: if (timer == 32'd0) begin
            k_hi        <= k_s;
            fault_q     <= fault_s;
            tt_byte_sel <= 1'b0;
            tt_start    <= 1'b0;
            timer       <= BLOCK_TIMEOUT;
            state       <= S_WAITCLR;
        end

        S_WAITCLR: if (!done_s) begin
            line[0]     <= hex(pos_cmd[15:12]);
            line[1]     <= hex(pos_cmd[11:8]);
            line[2]     <= hex(pos_cmd[7:4]);
            line[3]     <= hex(pos_cmd[3:0]);
            line[4]     <= " ";
            line[5]     <= hex(k_hi[7:4]);
            line[6]     <= hex(k_hi[3:0]);
            line[7]     <= hex(k_lo[7:4]);
            line[8]     <= hex(k_lo[3:0]);
            line[9]     <= " ";
            line[10]    <= fault_q ? "1" : "0";
            line[11]    <= 8'h0d;
            line[12]    <= 8'h0a;
            line_len    <= 4'd13;
            line_idx    <= 4'd0;
            after_print <= S_NEXT;
            state       <= S_PRINT;
        end else if (timer == 32'd0) begin
            msg("T", "0");
            after_print <= S_IDLE;
            state       <= S_PRINT;
        end

        S_NEXT: if (pos_cmd > SWEEP_HI - SWEEP_INC) begin
            msg("Z", "0");
            after_print <= S_IDLE;
            state       <= S_PRINT;
        end else begin
            pos_cmd <= pos_cmd + SWEEP_INC;
            state   <= S_SET;
        end

        S_PRINT: begin
            if (tx_start)
                tx_start <= 1'b0;
            else if (!tx_busy) begin
                if (line_idx == line_len)
                    state <= after_print;
                else begin
                    tx_data  <= line[line_idx];
                    tx_start <= 1'b1;
                    line_idx <= line_idx + 4'd1;
                end
            end
        end

        default: ; // S_ERROR: stay until the MMCM loses lock or reconfig
        endcase
    end

    assign led = {failed, sweeping, aligned, locked_s};
endmodule

`default_nettype wire
