module ControlUnit(
    input clk, rst,
    input [1:0] read_sel,
    output reg [2:0] rom_adr,
    output reg W, W_R,
    output reg [1:0]  DA, SA1, SA2, SA3, SA4,
    output reg [2:0] ram_adr
);

//Define states, Next/Present State, and output matrix element variables
parameter S0_idle = 0, S1_read_rom1 = 1, S2_read_rom2 = 2, S3_read_rom3 = 3, S4_read_rom4 = 4, S5_write_ram = 5, S6_read_ram = 6;
reg [2:0] NS, PS;
reg [1:0] elem; //represents the row-major index of the output matrix C = A * B

//Combinational State Transtion logic
always @(*) begin
    case(PS)
        S0_idle: NS = S1_read_rom1;
        S1_read_rom1: NS = S2_read_rom2;
        S2_read_rom2: NS = S3_read_rom3;
        S3_read_rom3: NS = S4_read_rom4;
        S4_read_rom4: NS = S5_write_ram;
        S5_write_ram: NS = (elem == 2'b11) ? S6_read_ram : S1_read_rom1; //if in index 3 (row 2 col 2) exit, otherwise read more data;
        S6_read_ram: NS = S6_read_ram; //remain in read mode until reset
        default: NS = S0_idle;
    endcase
end

//Sequential State Transition Logic
always @(posedge clk) begin
    if (rst == 1) begin
        PS <= S0_idle;
        elem <= 2'b00;
    end
    else begin
        PS <= NS;
        if ((PS == S5_write_ram) && (elem < 2'b11)) begin //increment elem if in write_ram state and elem<3
            elem <= elem + 2'b01;
        end
    end
end

//Control Unit Logic
always @(*) begin
    if (rst == 1'b1) begin
        rom_adr = 3'b000;
        W = 1'b0;
        DA = 2'b00;
        SA1 = 2'b00;
        SA2 = 2'b01;
        SA3 = 2'b10;
        SA4 = 2'b11;
        W_R = 1'b0;
        ram_adr = 3'b000;
    end
    else begin
        //Default values
        rom_adr = 3'b000;
        W = 1'b0;
        DA = 2'b00;
        SA1 = 2'b00; // reg 1 (a_{i,0})
        SA2 = 2'b01; // reg 2 (a_{i,1})
        SA3 = 2'b10; // reg 3 (b_{0,j})
        SA4 = 2'b11; // reg 4 (b_{1,j})
        W_R = 1'b0;
        ram_adr = 3'b000;

        case(PS)
            S0_idle: begin
                //hold default values
            end
            S1_read_rom1: begin //read line from rom and write to reg file slot 0 (DA = 00)
                rom_adr = {1'b0, elem[1], 1'b0}; //Load a_{i,0} into reg 1
                W = 1'b1;
                DA = 2'b00;
            end
            S2_read_rom2: begin //read line from rom and write to reg file slot 1 (DA = 01)
                rom_adr = {1'b0, elem[1], 1'b1}; //Load a_{i,1} into reg 2
                W = 1'b1;
                DA = 2'b01;
            end
            S3_read_rom3: begin //read line from rom and write to reg file slot 1 (DA = 10)
                rom_adr = {1'b1, 1'b0, elem[0]}; //Load b_{0,j} into reg 3;
                W = 1'b1;
                DA = 2'b10;
            end
            S4_read_rom4: begin //read line from rom and write to reg file slot 1 (DA = 11)
                rom_adr = {1'b1, 1'b1, elem[0]}; //Load b_{1,j} into reg 4;
                W = 1'b1;
                DA = 2'b11;
            end
            S5_write_ram: begin //write to desired ram line (0-3)
                W_R = 1'b1;
                ram_adr = {1'b0, elem}; //Note that, becase our RAM design permits 8 values to be stored, we only make use of the first 4 lines
            end
            S6_read_ram: begin //loop state used to read desired element of output matrix c
                W_R = 1'b0;
                ram_adr = {1'b0, read_sel};
            end
            default: begin
                rom_adr = 3'b000;
                W = 1'b0;
                DA = 2'b00;
                SA1 = 2'b00;
                SA2 = 2'b01;
                SA3 = 2'b10;
                SA4 = 2'b11;
                W_R = 1'b0;
                ram_adr = 3'b000;
            end
        endcase
    end
end

endmodule