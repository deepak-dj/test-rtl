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

parameter IDLE      = 3'd0;
parameter PREPARE   = 3'd1;
parameter VALVE_A   = 3'd2;
parameter VALVE_B   = 3'd3;
parameter COMPLETE  = 3'd4;
parameter FAULT     = 3'd5;

reg [2:0] state;
reg [3:0] counter;

always @(posedge clk or posedge rst)
begin
    if(rst)
    begin
        state <= IDLE;
        valve_a <= 0;
        valve_b <= 0;
        done <= 0;
        fault <= 0;
        counter <= 0;
    end
    else
    begin
        case(state)

        IDLE:
        begin
            done <= 0;
            fault <= 0;
            if(start)
                state <= PREPARE;
        end

        PREPARE:
        begin
            counter <= 0;
            state <= VALVE_A;
        end

        VALVE_A:
        begin
            valve_a <= 1;
            if(counter == 4)
            begin
                valve_a <= 0;
                counter <= 0;
                state <= VALVE_B;
            end
            else
                counter <= counter + 1;
        end

        VALVE_B:
        begin
            valve_b <= 1;
            if(counter == 4)
            begin
                valve_b <= 0;
                counter <= 0;
                state <= COMPLETE;
            end
            else
                counter <= counter + 1;
        end

        COMPLETE:
        begin
            done <= 1;
            state <= IDLE;
        end

        FAULT:
        begin
            valve_a <= 0;
            valve_b <= 0;
            fault <= 1;
        end

        endcase

        if(emergency_stop)
            state <= FAULT;
    end
end

endmodule