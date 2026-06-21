`timescale 1ns/1ps
module clk_en #(
    parameter integer CLK_HZ  = 50_000_000,
    parameter integer TICK_HZ = 1000
)(
    input  wire clk, rst_n,
    output reg  tick
);
    localparam integer DIVIDER_MAX = CLK_HZ / TICK_HZ;
    reg [$clog2(DIVIDER_MAX)-1:0] internal_counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            internal_counter <= 0;
            tick             <= 1'b0;
        end else begin
            tick <= 1'b0;
            if (internal_counter == (DIVIDER_MAX - 1)) begin
                internal_counter <= 0;
                tick             <= 1'b1;
            end else begin
                internal_counter <= internal_counter + 1'b1;
            end
        end
    end
endmodule