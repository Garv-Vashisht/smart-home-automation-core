`timescale 1ns/1ps
module debounce #(
    parameter integer SATURATION_LIMIT = 5
)(
    input  wire clk, rst_n, tick, async_in,
    output reg  cleansed_level, rise_edge_pulse
);
    reg stage1_ff, stage2_ff;
    always @(posedge clk) begin
        stage1_ff <= async_in;
        stage2_ff <= stage1_ff;
    end

    reg [$clog2(SATURATION_LIMIT+1)-1:0] debounce_counter;
    reg stable_state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            debounce_counter <= 0;
            stable_state     <= 1'b0;
            cleansed_level   <= 1'b0;
            rise_edge_pulse  <= 1'b0;
        end else begin
            rise_edge_pulse <= 1'b0;
            if (tick) begin
                if (stage2_ff != stable_state) begin
                    debounce_counter <= debounce_counter + 1'b1;
                    if (debounce_counter == (SATURATION_LIMIT - 1)) begin
                        stable_state     <= stage2_ff;
                        debounce_counter <= 0;
                    end
                end else begin
                    debounce_counter <= 0;
                end
                cleansed_level <= stable_state;
                if (stable_state && !cleansed_level) begin
                    rise_edge_pulse <= 1'b1;
                end
            end
        end
    end
endmodule