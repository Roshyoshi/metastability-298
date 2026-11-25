`timescale 1ns / 1ps
`default_nettype none

// Finds how many 50 ns slots the early clock must move to land in the same
// trial slot as the chip's capture edge.
//
// A trial is four clk20 periods. `ph` counts clk20 rising edges mod 4, so
// each rising edge has a slot number. Both inputs are high for 100 ns
// starting just after the edge that launched them: cap_mon (uio[4]) after the
// capture edge, early_ref after the early clock's own rising edge. They are
// sampled on clk20's falling edge, 25 ns after a rising edge, so the first
// high sample names the slot that launched the pulse as long as the round
// trip (FPGA pin -> chip -> monitor -> FPGA pin) is under 25 ns.
//
// early_ref is the FPGA's own 5 MHz clock, not a chip pin: the chip's early
// monitor (uio[5]) shows the ua[0] delay line, not the bank's ui[5] input.
// The two ODDRs give clk20 and clk5 the same latency to their pins, so the
// slot of clk5 inside the FPGA is the slot of ui[5] at the chip.
//
//   slot      0     1     2     3     0
//   clk20   _/~\_/~\_/~\_/~\_/~\_
//   cap_mon  ___/~~~~~~~~~\________/~~   rises in slot 0
//   samples     ^0  ^1  ^2  ^3           first high sample: slot 0
//
// diff = capture slot - early slot (mod 4), the number of slots to delay the
// early clock by. stable means the last AGREE trials all gave the same diff.

module slot_probe #(
    parameter integer AGREE = 8
) (
    input  wire       clk20,
    input  wire       cap_mon,
    input  wire       early_ref,
    output wire [1:0] diff,
    output wire       stable
);
    reg [1:0] ph = 2'd0;

    always @(posedge clk20)
        ph <= ph + 2'd1;

    (* IOB = "TRUE" *)       reg cap_s0   = 1'b0;
    (* ASYNC_REG = "TRUE" *) reg early_s0 = 1'b0;
    (* ASYNC_REG = "TRUE" *) reg cap_s1   = 1'b0;
    (* ASYNC_REG = "TRUE" *) reg early_s1 = 1'b0;
    reg       cap_s2   = 1'b0;
    reg       early_s2 = 1'b0;
    reg [1:0] tag0     = 2'd0;
    reg [1:0] tag1     = 2'd0;

    // tagN is the slot of the sample in stage N.
    always @(negedge clk20) begin
        cap_s0   <= cap_mon;
        early_s0 <= early_ref;
        tag0     <= ph;
        cap_s1   <= cap_s0;
        early_s1 <= early_s0;
        tag1     <= tag0;
        cap_s2   <= cap_s1;
        early_s2 <= early_s1;
    end

    wire cap_rise   = cap_s1 & ~cap_s2;
    wire early_rise = early_s1 & ~early_s2;

    reg [1:0] early_slot = 2'd0;
    reg       early_seen = 1'b0;
    reg [1:0] last_diff  = 2'd0;
    reg [3:0] agree      = 4'd0;
    reg [4:0] quiet      = 5'd0;

    wire [1:0] early_now = early_rise ? tag1 : early_slot;
    wire [1:0] cur_diff  = tag1 - early_now;

    always @(negedge clk20) begin
        if (early_rise) begin
            early_slot <= tag1;
            early_seen <= 1'b1;
        end

        if (cap_rise && (early_seen || early_rise)) begin
            quiet     <= 5'd0;
            last_diff <= cur_diff;
            if (cur_diff != last_diff)
                agree <= 4'd0;
            else if (agree != AGREE)
                agree <= agree + 4'd1;
        end else if (quiet != 5'd31) begin
            quiet <= quiet + 5'd1;
        end else begin
            // No capture for 31 clk20 periods (the chip is in reset or not
            // clocked): forget everything.
            agree      <= 4'd0;
            early_seen <= 1'b0;
        end
    end

    assign diff   = last_diff;
    assign stable = (agree == AGREE);
endmodule

`default_nettype wire
