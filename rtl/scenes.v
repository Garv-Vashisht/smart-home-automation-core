`timescale 1ns/1ps
module scenes (
    input  wire       clk,
    input  wire [2:0] scene_address_idx,
    output reg  [7:0] rom_duty_L0, rom_duty_L1, rom_duty_L2, rom_duty_L3,
    output reg  [7:0] rom_duty_F0, rom_duty_F1,
    output reg  [3:0] rom_relays_out
);
    always @(posedge clk) begin
        case (scene_address_idx)
            3'd0: begin
                rom_duty_L0 = 8'd0;   rom_duty_L1 = 8'd0;   rom_duty_L2 = 8'd0;   rom_duty_L3 = 8'd0;
                rom_duty_F0 = 8'd0;   rom_duty_F1 = 8'd0;   rom_relays_out = 4'b0000;
            end
            3'd1: begin
                rom_duty_L0 = 8'd128; rom_duty_L1 = 8'd90;  rom_duty_L2 = 8'd40;  rom_duty_L3 = 8'd0;
                rom_duty_F0 = 8'd64;  rom_duty_F1 = 8'd0;   rom_relays_out = 4'b0011;
            end
            3'd2: begin
                rom_duty_L0 = 8'd255; rom_duty_L1 = 8'd255; rom_duty_L2 = 8'd0;   rom_duty_L3 = 8'd0;
                rom_duty_F0 = 8'd180; rom_duty_F1 = 8'd128; rom_relays_out = 4'b1111;
            end
            3'd3: begin
                rom_duty_L0 = 8'd15;  rom_duty_L1 = 8'd0;   rom_duty_L2 = 8'd0;   rom_duty_L3 = 8'd15;
                rom_duty_F0 = 8'd0;   rom_duty_F1 = 8'd0;   rom_relays_out = 4'b0000;
            end
            default: begin
                rom_duty_L0 = 8'd0;   rom_duty_L1 = 8'd0;   rom_duty_L2 = 8'd0;   rom_duty_L3 = 8'd0;
                rom_duty_F0 = 8'd0;   rom_duty_F1 = 8'd0;   rom_relays_out = 4'b0000;
            end
        endcase
    end
endmodule