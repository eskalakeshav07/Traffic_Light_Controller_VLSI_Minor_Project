`timescale 1ns / 1ps

module Traffic_Light_Time_tb;

    reg clk;
    reg clr;
    wire [5:0] lights;

    Traffic_Light_Time dut (
        .clk(clk),
        .clr(clr),
        .lights(lights)
    );

    initial begin
        clk = 0;
        clr = 1;
        #25;
        clr = 0;
        #1000;
        $finish;
    end

    always #10 clk = ~clk;

endmodule
