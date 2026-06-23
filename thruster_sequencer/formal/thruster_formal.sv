module thruster_formal;

    reg clk;
    reg rst;
    reg start;
    reg emergency_stop;

    wire valve_a;
    wire valve_b;
    wire done;
    wire fault;

    thruster_sequencer dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .emergency_stop(emergency_stop),
        .valve_a(valve_a),
        .valve_b(valve_b),
        .done(done),
        .fault(fault)
    );

    // Formal clock
    always #1 clk = ~clk;

    // ---------------------------
    // Safety Properties
    // ---------------------------

    always @(posedge clk) begin

        // Both valves should never be active together
        assert (!(valve_a && valve_b));

        // done and fault should never be active together
        assert (!(done && fault));

        // FSM state must remain valid
        assert (dut.state <= 3'd5);

        // Counter must stay within its expected range
        assert (dut.counter <= 4'd4);

    end

    // ---------------------------
    // Emergency Stop Property
    // ---------------------------

    always @(posedge clk) begin
        if (emergency_stop) begin
            assert (dut.state == dut.FAULT ||
                    dut.state == dut.IDLE ||
                    fault);
        end
    end

endmodule