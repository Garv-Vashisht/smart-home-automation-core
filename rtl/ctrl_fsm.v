`timescale 1ns/1ps
module ctrl_fsm (
    input  wire       clk, rst_n, pir_sensor, ldr_dark, overcurrent_fault, manual_event_stroke,
    input  wire       scheduler_event_stroke,
    input  wire [2:0] scheduler_scene_idx,
    input  wire [7:0] rom_L0, rom_L1, rom_L2, rom_L3, rom_F0, rom_F1,
    input  wire [3:0] rom_R,
    output reg  [7:0] active_duty_L0, active_duty_L1, active_duty_L2, active_duty_L3,
    output reg  [7:0] active_duty_F0, active_duty_F1,
    output reg  [3:0] system_relays_mask,
    output reg        alarm_indicator_pin,
    output reg  [1:0] current_state_out
);
    localparam [1:0] STATE_MANUAL = 2'b00, STATE_SCHED  = 2'b01, STATE_AUTO   = 2'b02, STATE_ALARM  = 2'b03;
    reg [1:0] internal_state, subsequent_state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) internal_state <= STATE_MANUAL;
        else        internal_state <= subsequent_state;
    end

    always @(*) begin
        subsequent_state = internal_state;
        current_state_out = internal_state;
        if (overcurrent_fault) begin
            subsequent_state = STATE_ALARM;
        end else begin
            case (internal_state)
                STATE_ALARM:  if (!overcurrent_fault) subsequent_state = STATE_MANUAL;
                STATE_MANUAL: if (pir_sensor && ldr_dark) subsequent_state = STATE_AUTO;
                              else if (scheduler_event_stroke) subsequent_state = STATE_SCHED;
                STATE_SCHED:  if (manual_event_stroke) subsequent_state = STATE_MANUAL;
                              else if (pir_sensor && ldr_dark) subsequent_state = STATE_AUTO;
                STATE_AUTO:   if (manual_event_stroke) subsequent_state = STATE_MANUAL;
                              else if (!pir_sensor) subsequent_state = STATE_MANUAL;
            endcase
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            active_duty_L0 <= 8'h00; active_duty_L1 <= 8'h00; active_duty_L2 <= 8'h00; active_duty_L3 <= 8'h00;
            active_duty_F0 <= 8'h00; active_duty_F1 <= 8'h00; system_relays_mask <= 4'b0000; alarm_indicator_pin <= 1'b0;
        end else begin
            case (subsequent_state)
                STATE_ALARM: begin
                    active_duty_L0 <= 8'h00; active_duty_L1 <= 8'h00; active_duty_L2 <= 8'h00; active_duty_L3 <= 8'h00;
                    active_duty_F0 <= 8'h00; active_duty_F1 <= 8'h00; system_relays_mask <= 4'b0000; alarm_indicator_pin <= 1'b1;
                end
                STATE_MANUAL: begin
                    active_duty_L0 <= 8'd200; active_duty_L1 <= 8'd0; active_duty_L2 <= 8'd0; active_duty_L3 <= 8'd0;
                    active_duty_F0 <= 8'd128; active_duty_F1 <= 8'd0; system_relays_mask <= 4'b0101; alarm_indicator_pin <= 1'b0;
                end
                STATE_SCHED, STATE_AUTO: begin
                    active_duty_L0 <= rom_L0; active_duty_L1 <= rom_L1; active_duty_L2 <= rom_L2; active_duty_L3 <= rom_L3;
                    active_duty_F0 <= rom_F0; active_duty_F1 <= rom_F1; system_relays_mask <= rom_R; alarm_indicator_pin <= 1'b0;
                end
            endcase
        end
    end
endmodule