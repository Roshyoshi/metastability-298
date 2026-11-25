`timescale 1ns / 1ps
`default_nettype none

// Walks the MMCM's fine phase shift to `target`, one step at a time.
//
// The MMCM takes one PSEN pulse, shifts by one step (1/56 of the VCO
// period), and raises PSDONE some cycles later; the next PSEN may only come
// after that. `pos` counts steps from the origin. `set_origin` makes the
// current phase position 0 without moving the clock.

module phase_stepper (
    input  wire               clk,      // also PSCLK
    input  wire               rst,
    input  wire signed [15:0] target,
    input  wire               set_origin,
    output reg  signed [15:0] pos,
    output wire               busy,
    output reg                psen,
    output reg                psincdec,
    input  wire               psdone
);
    reg waiting = 1'b0;

    initial begin
        pos      = 16'sd0;
        psen     = 1'b0;
        psincdec = 1'b0;
    end

    always @(posedge clk) begin
        psen <= 1'b0;
        if (rst) begin
            pos     <= 16'sd0;
            waiting <= 1'b0;
        end else if (waiting) begin
            if (psdone) begin
                pos     <= psincdec ? pos + 16'sd1 : pos - 16'sd1;
                waiting <= 1'b0;
            end
        end else if (set_origin) begin
            pos <= 16'sd0;
        end else if (target != pos) begin
            psen     <= 1'b1;
            psincdec <= (target > pos); // increment = later
            waiting  <= 1'b1;
        end
    end

    assign busy = waiting || (target != pos);
endmodule

`default_nettype wire
