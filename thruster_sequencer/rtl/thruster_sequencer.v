`timescale 1ns/1ps

module thruster_sequencer(
    input clk,
    input rst,
    input start,
    input emergency_stop,

    output reg valve_a,
    output reg valve_b,
    output reg done,
    output reg fault
);

localparam [2:0] IDLE     = 3'd0;
localparam [2:0] PREPARE  = 3'd1;
localparam [2:0] VALVE_A  = 3'd2;
localparam [2:0] VALVE_B  = 3'd3;
localparam [2:0] COMPLETE = 3'd4;
localparam [2:0] FAULT    = 3'd5;

reg [2:0] state;
reg [3:0] counter;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state    <= IDLE;
        valve_a  <= 1'b0;
        valve_b  <= 1'b0;
        done     <= 1'b0;
        fault    <= 1'b0;
        counter  <= 4'd0;
    end
    else begin
        case (state)

            IDLE: begin
                done  <= 1'b0;
                fault <= 1'b0;
                if (start)
                    state <= PREPARE;
            end

            PREPARE: begin
                counter <= 4'd0;
                state   <= VALVE_A;
            end

            VALVE_A: begin
                valve_a <= 1'b1;

                if (counter == 4) begin
                    valve_a <= 1'b0;
                    counter <= 4'd0;
                    state   <= VALVE_B;
                end
                else begin
                    counter <= counter + 1'b1;
                end
            end

            VALVE_B: begin
                valve_b <= 1'b1;

                if (counter == 4) begin
                    valve_b <= 1'b0;
                    counter <= 4'd0;
                    state   <= COMPLETE;
                end
                else begin
                    counter <= counter + 1'b1;
                end
            end

            COMPLETE: begin
                done  <= 1'b1;
                state <= IDLE;
            end

            FAULT: begin
                valve_a <= 1'b0;
                valve_b <= 1'b0;
                fault   <= 1'b1;
            end

            default: begin
                state <= IDLE;
            end

        endcase

        if (emergency_stop)
            state <= FAULT;
    end
end

endmodule