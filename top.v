module top(
    input clk, rst,
    input [1:0] read_sel,

    output [6:0] cat,
    output [3:0] an,
    output rdy
);
    //Wires for Control unit
    wire W_R, W; 
    wire [1:0] DA, SA1, SA2, SA3, SA4;
    wire [2:0] rom_adr, ram_adr;

    ControlUnit uut0(
        .clk(clk),
        .rst(rst),
        .read_sel(read_sel),
        .W_R(W_R),
        .W(W),
        .DA(DA),
        .SA1(SA1),
        .SA2(SA2),
        .SA3(SA3),
        .SA4(SA4),
        .rom_adr(rom_adr),
        .ram_adr(ram_adr)
    );

    //Wires for ROM
    wire [3:0] ROM_data;

    ROM uut1(
        .ROM_addr(rom_adr),
        .ROM_data(ROM_data)
    );

    //Wires for reg file
    wire [3:0] data_out1, data_out2, data_out3, data_out4;

    RegFile uut2(
        .clk(clk),
        .rst(rst),
        .W(W),
        .DA(DA),
        .SA1(SA1),
        .SA2(SA2),
        .SA3(SA3),
        .SA4(SA4),
        .data_in(ROM_data),
        .data_out1(data_out1),
        .data_out2(data_out2),
        .data_out3(data_out3),
        .data_out4(data_out4)
    );

    //Wires for multiplier
    wire [7:0] productin;

    accumulator uut3(
        .a0(data_out1),
        .a1(data_out2),
        .b0(data_out3),
        .b1(data_out4),
        .p(productin)
    );

    //Wires for RAM
    wire [7:0] o_read_data;

    RAM uut4(
        .i_clk(clk),
        .i_rst(rst),
        .i_write_en(W_R),
        .i_addr(ram_adr),
        .i_write_data(productin),
        .o_read_data(o_read_data)
    );

    SevenSegDisplay uut5(
        .clk(clk),
        .rst(rst),
        .product(o_read_data),
        .cat(cat),
        .an(an),
        .rdy(rdy)
    );

endmodule 