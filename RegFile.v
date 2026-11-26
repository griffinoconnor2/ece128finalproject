module RegFile (
    input W, clk, rst,
    input [1:0] DA, SA1, SA2, SA3, SA4,
    input [3:0] data_in, //from rom
    output [3:0] data_out1, data_out2, data_out3, data_out4
);

//Declare registers
reg [3:0] regs [0:3];

//Sequential decoder logic to write registers
always @(posedge clk) begin
    if (rst == 1'b1) begin
        regs[0] <= 4'b0000;
        regs[1] <= 4'b0000;
        regs[2] <= 4'b0000;
        regs[3] <= 4'b0000;
    end
    else if (W == 1'b1) begin //write mode enabled
        case(DA) //decode 2 bit DA to determine register to overwrite
            2'b00: regs[0] <= data_in; 
            2'b01: regs[1] <= data_in;
            2'b10: regs[2] <= data_in;
            2'b11: regs[3] <= data_in;
        endcase
    end
end

//Output assignment. Note that we switched from conditional mux selection to array index assignment in order to accomodate the simultaneous assignment of 4 outputs at once
assign data_out1 = regs[SA1];
assign data_out2 = regs[SA2];
assign data_out3 = regs[SA3];
assign data_out4 = regs[SA4];

endmodule