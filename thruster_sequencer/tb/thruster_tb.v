`timescale 1ns/1ps

module thruster_tb;

reg clk;
reg rst;
reg start;
reg emergency_stop;

wire valve_a;
wire valve_b;
wire done;
wire fault;

thruster_sequencer DUT(
    .clk(clk),
    .rst(rst),
    .start(start),
    .emergency_stop(emergency_stop),
    .valve_a(valve_a),
    .valve_b(valve_b),
    .done(done),
    .fault(fault)
);

always #5 clk = ~clk;

initial
begin
    $dumpfile("thruster.vcd");
    $dumpvars(0,thruster_tb);

    clk = 0;
    rst = 1;
    start = 0;
    emergency_stop = 0;

    #20 rst = 0;

    #20 start = 1;
    #10 start = 0;

    #150;

    emergency_stop = 1;
    #20;

    $finish;
end

endmodule