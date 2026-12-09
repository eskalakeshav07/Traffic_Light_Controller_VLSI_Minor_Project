`timescale 1ns / 1ps

module Traffic_Light_Sensor_tb;

    reg clk;
    reg clr;
    reg SNS1;
    reg SNS2;
    wire [1:0] TL1, TL2;

    Traffic_Light_Sensor dut (
        .clk(clk),
        .clr(clr),
        .SNS1(SNS1),
        .SNS2(SNS2),
        .TL1(TL1),
        .TL2(TL2)
    );

    initial begin
        clk = 1;
        clr = 1;
        SNS1 = 0;
        SNS2 = 0;
        #13;
        clr = 0;

        SNS1 = 0; SNS2 = 0; #(10);
        SNS1 = 0; SNS2 = 1; #(40);
        SNS1 = 0; SNS2 = 0; #(40);
        SNS1 = 1; SNS2 = 0; #(30);
        SNS1 = 0; SNS2 = 0; #(20);
        SNS1 = 0; SNS2 = 1;

        #100;
        $finish;
    end

    always begin
        clk = 1;
        forever #(10/2) clk = ~clk;
    end

endmodule
