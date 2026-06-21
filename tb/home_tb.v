`timescale 1ns/1ps
module home_tb;
    reg clk, rst_n;
    reg pir_sensor, ldr_dark, overcurrent_fault;
    reg btn_manual, btn_scheduler;
    reg [2:0] scheduler_scene_idx;

    wire L0_PWM, L1_PWM, L2_PWM, L3_PWM;
    wire F0_PWM, F1_PWM;
    wire [3:0] system_relays;
    wire alarm_led;
    wire [1:0] current_state;

    top uut (
        .clk(clk), .rst_n(rst_n),
        .pir_sensor(pir_sensor), .ldr_dark(ldr_dark), .overcurrent_fault(overcurrent_fault),
        .btn_manual(btn_manual), .btn_scheduler(btn_scheduler),
        .scheduler_scene_idx(scheduler_scene_idx),
        .L0_PWM(L0_PWM), .L1_PWM(L1_PWM), .L2_PWM(L2_PWM), .L3_PWM(L3_PWM),
        .F0_PWM(F0_PWM), .F1_PWM(F1_PWM),
        .system_relays(system_relays), .alarm_led(alarm_led),
        .current_state(current_state)
    );

    always #10 clk = ~clk; // 50MHz Clock Generation

    initial begin
        $dumpfile("waveforms/home_simulation.vcd");
        $dumpvars(0, home_tb);

        // System Initialization
        clk = 0; rst_n = 0;
        pir_sensor = 0; ldr_dark = 0; overcurrent_fault = 0;
        btn_manual = 0; btn_scheduler = 0; scheduler_scene_idx = 3'd0;

        #100 rst_n = 1;
        
        // Scenario 1: Manual Mode Verification
        #200;
        
        // Scenario 2: Auto Mode Trigger (Sensors active)
        #500 pir_sensor = 1; ldr_dark = 1;
        #1000;
        
        // Scenario 3: Emergency Overcurrent Fault
        #500 overcurrent_fault = 1;
        #500 overcurrent_fault = 0;
        
        // Scenario 4: Time-Based Scheduler Input
        #500 scheduler_scene_idx = 3'd2; btn_scheduler = 1;
        #100 btn_scheduler = 0;
        
        #2000;
        $display("[SIMULATION COMPLETE] Traces compiled into waveforms/home_simulation.vcd");
        $finish;
    end
endmodule