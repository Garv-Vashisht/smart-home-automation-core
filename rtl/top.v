`timescale 1ns/1ps
module top (
    input  wire       clk, rst_n,
    input  wire       pir_sensor, ldr_dark, overcurrent_fault,
    input  wire       btn_manual, btn_scheduler,
    input  wire [2:0] scheduler_scene_idx,
    output wire        L0_PWM, L1_PWM, L2_PWM, L3_PWM,
    output wire        F0_PWM, F1_PWM,
    output wire [3:0] system_relays,
    output wire        alarm_led,
    output wire [1:0] current_state
);
    wire tick_1k;
    wire manual_stroke, sched_stroke;

    // Timebase Generation
    clk_en #(.CLK_HZ(50_000_000), .TICK_HZ(1000)) u_clk_en (
        .clk(clk), .rst_n(rst_n), .tick(tick_1k)
    );

    // Input Conditioning
    debounce u_db_manual (
        .clk(clk), .rst_n(rst_n), .tick(tick_1k), .async_in(btn_manual),
        .cleansed_level(), .rise_edge_pulse(manual_stroke)
    );

    debounce u_db_sched (
        .clk(clk), .rst_n(rst_n), .tick(tick_1k), .async_in(btn_scheduler),
        .cleansed_level(), .rise_edge_pulse(sched_stroke)
    );

    // Look-Up ROM Scenes
    wire [7:0] r_L0, r_L1, r_L2, r_L3, r_F0, r_F1;
    wire [3:0] r_relays;

    scenes u_scenes (
        .clk(clk), .scene_address_idx(scheduler_scene_idx),
        .rom_duty_L0(r_L0), .rom_duty_L1(r_L1), .rom_duty_L2(r_L2), .rom_duty_L3(r_L3),
        .rom_duty_F0(r_F0), .rom_duty_F1(r_F1), .rom_relays_out(r_relays)
    );

    // Central Controller
    wire [7:0] d_L0, d_L1, d_L2, d_L3, d_F0, d_F1;

    ctrl_fsm u_fsm (
        .clk(clk), .rst_n(rst_n),
        .pir_sensor(pir_sensor), .ldr_dark(ldr_dark), .overcurrent_fault(overcurrent_fault),
        .manual_event_stroke(manual_stroke), .scheduler_event_stroke(sched_stroke),
        .scheduler_scene_idx(scheduler_scene_idx),
        .rom_L0(r_L0), .rom_L1(r_L1), .rom_L2(r_L2), .rom_L3(r_L3), .rom_F0(r_F0), .rom_F1(r_F1),
        .rom_R(r_relays),
        .active_duty_L0(d_L0), .active_duty_L1(d_L1), .active_duty_L2(d_L2), .active_duty_L3(d_L3),
        .active_duty_F0(d_F0), .active_duty_F1(d_F1),
        .system_relays_mask(system_relays), .alarm_indicator_pin(alarm_led),
        .current_state_out(current_state)
    );

    // PWM Channel Drivers
    pwm8 pwm_L0 (.clk(clk), .rst_n(rst_n), .tick_1k(tick_1k), .target_duty(d_L0), .pwm_waveform_out(L0_PWM));
    pwm8 pwm_L1 (.clk(clk), .rst_n(rst_n), .tick_1k(tick_1k), .target_duty(d_L1), .pwm_waveform_out(L1_PWM));
    pwm8 pwm_L2 (.clk(clk), .rst_n(rst_n), .tick_1k(tick_1k), .target_duty(d_L2), .pwm_waveform_out(L2_PWM));
    pwm8 pwm_L3 (.clk(clk), .rst_n(rst_n), .tick_1k(tick_1k), .target_duty(d_L3), .pwm_waveform_out(L3_PWM));
    pwm8 pwm_F0 (.clk(clk), .rst_n(rst_n), .tick_1k(tick_1k), .target_duty(d_F0), .pwm_waveform_out(F0_PWM));
    pwm8 pwm_F1 (.clk(clk), .rst_n(rst_n), .tick_1k(tick_1k), .target_duty(d_F1), .pwm_waveform_out(F1_PWM));

endmodule