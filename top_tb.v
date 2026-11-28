`timescale 1ns/1ps

module top_tb;
    reg clk, rst;
    reg [1:0] read_sel;

    wire [6:0] cat;
    wire [3:0] an;
    wire rdy;

    top uut(
        .clk(clk),
        .rst(rst),
        .read_sel(read_sel),
        .cat(cat),
        .an(an),
        .rdy(rdy)
    );

    always #5 clk = ~clk;

    initial begin
        //Initialize
        clk = 0;
        rst = 1;
        read_sel = 2'b00;

        #20;
        rst = 1'b0; //Reslease reset after two clock cyles
        #2500; //Wait for control unit to be finished

        //Run through each element in the resultant matrix
        read_sel = 2'b00;
        #600
        read_sel = 2'b01;
        #600
        read_sel = 2'b10;
        #600
        read_sel = 2'b11;
        #600

        $finish;
    end
endmodule