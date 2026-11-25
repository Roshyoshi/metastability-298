`timescale 1ns / 1ps
`default_nettype none

// 8N1 transmitter. `start` is taken when `busy` is low.

module uart_tx #(
    parameter integer CLKS_PER_BIT = 868
) (
    input  wire       clk,
    input  wire       start,
    input  wire [7:0] data,
    output reg        busy,
    output reg        tx
);
    reg [9:0]  frame = 10'h3ff;
    reg [3:0]  bits  = 4'd0;
    reg [15:0] count = 16'd0;

    initial begin
        busy = 1'b0;
        tx   = 1'b1;
    end

    always @(posedge clk) begin
        if (!busy) begin
            tx <= 1'b1;
            if (start) begin
                frame <= {1'b1, data, 1'b0};
                bits  <= 4'd0;
                count <= 16'd0;
                busy  <= 1'b1;
            end
        end else if (count != 16'd0) begin
            count <= count - 16'd1;
        end else if (bits == 4'd10) begin
            busy <= 1'b0;
        end else begin
            tx    <= frame[0];
            frame <= {1'b1, frame[9:1]};
            bits  <= bits + 4'd1;
            count <= CLKS_PER_BIT - 1;
        end
    end
endmodule

`default_nettype wire
