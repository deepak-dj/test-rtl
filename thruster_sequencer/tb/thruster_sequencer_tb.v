`timescale 1ns/1ps

module thruster_sequencer_tb;

reg clk;
reg rst;
reg start;
reg emergency_stop;

wire valve_a;
wire valve_b;
wire done;
wire fault;

// DUT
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

// Clock generation: 10 ns period
always #5 clk = ~clk;

initial begin
    $dumpfile("thruster.vcd");
    $dumpvars(0, thruster_sequencer_tb);

    // Initialize signals
    clk = 1'b0;
    rst = 1'b1;
    start = 1'b0;
    emergency_stop = 1'b0;

    // Apply reset
    #20;
    rst = 1'b0;

    // Start sequence
    #20;
    start = 1'b1;

    #10;
    start = 1'b0;

    // Wait for normal completion
    #150;

    // Trigger emergency stop
    emergency_stop = 1'b1;

    #20;

    $finish;
end

endmodule
