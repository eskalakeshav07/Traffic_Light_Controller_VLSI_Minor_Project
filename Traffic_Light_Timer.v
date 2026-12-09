`timescale 1ns / 1ps
// Project 01 - Traffic Light Controller (Timer based)
// States: S0 -> S1 -> S2 -> S3 -> S4 -> S5 -> S0 ...

module Traffic_Light_Time(
    input wire clk,
    input wire clr,
    output reg [5:0] lights
);

    reg [2:0] state;
    reg [3:0] count;

    parameter S0 = 3'b000, S1 = 3'b001, S2 = 3'b010,
              S3 = 3'b011, S4 = 3'b100, S5 = 3'b101;

    parameter SEC5 = 4'b1111, SEC1 = 4'b0011; // 15 and 3 cycles for simulation

    // State transition + counter (sequential)
    always @(posedge clk or posedge clr)
    begin
        if (clr == 1)
        begin
            state <= S0;
            count <= 0;
        end
        else
        begin
            case (state)
                S0: if (count < SEC5)
                    begin
                        state <= S0;
                        count <= count + 1;
                    end
                    else
                    begin
                        state <= S1;
                        count <= 0;
                    end

                S1: if (count < SEC1)
                    begin
                        state <= S1;
                        count <= count + 1;
                    end
                    else
                    begin
                        state <= S2;
                        count <= 0;
                    end

                S2: if (count < SEC1)
                    begin
                        state <= S2;
                        count <= count + 1;
                    end
                    else
                    begin
                        state <= S3;
                        count <= 0;
                    end

                S3: if (count < SEC5)
                    begin
                        state <= S3;
                        count <= count + 1;
                    end
                    else
                    begin
                        state <= S4;
                        count <= 0;
                    end

                S4: if (count < SEC1)
                    begin
                        state <= S4;
                        count <= count + 1;
                    end
                    else
                    begin
                        state <= S5;
                        count <= 0;
                    end

                S5: if (count < SEC1)
                    begin
                        state <= S5;
                        count <= count + 1;
                    end
                    else
                    begin
                        state <= S0;
                        count <= 0;
                    end

                default: begin
                    state <= S0;
                    count <= 0;
                end
            endcase
        end
    end

    // Output decode (combinational)
    // lights[5:3] = TL1 Red,Yellow,Green ; lights[2:0] = TL2 Red,Yellow,Green
    always @(*)
    begin
        case (state)
            S0: lights = 6'b100001; // red green
            S1: lights = 6'b100010; // red yellow
            S2: lights = 6'b100100; // red red
            S3: lights = 6'b001100; // green red
            S4: lights = 6'b010100; // yellow red
            S5: lights = 6'b100100; // red red
            default: lights = 6'b100001; // red green
        endcase
    end

endmodule
