`timescale 1ns/1ps
module pwm8 (
    input  wire       clk, rst_n, tick_1k,
    input  wire [7:0] target_duty,
    output reg        pwm_waveform_out
);
    reg [7:0] phase_accumulator;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            phase_accumulator <= 8'h00;
            pwm_waveform_out  <= 1'b0;
        end else if (tick_1k) begin
            phase_accumulator <= phase_accumulator + 1'b1;
            pwm_waveform_out  <= (phase_accumulator < target_duty);
        end
    end
endmodule