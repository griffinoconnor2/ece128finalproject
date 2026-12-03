1. Objectives

The goal of this project is to implement a complete 2x2 matrix multiplication system on Basys 3 FPGA hardware. The system will read the elements of two matrices, A and B, from ROM to produce and store the resulting output matrix C in RAM. Individual elements of C will be accessible via 2 of the board’s switches and will output to the board’s seven segment display (7SD). This implementation will require an internal Finite State Machine (FSM) Control Unit to control the flow of data, a register file to store intermediate values, RAM and ROM, and an accumulator to perform the multiplication and addition operations.

2. Introduction

We found the most straightforward avenue towards our implementation to be the reuse of a previous lab (Lab #10, Full System Design) with some modifications to perform matrix multiplication rather than the basic multiplication of two integers. From the existing modules, ROM, RAM, and the SevenSegDisplay modules were left intact, with ControlUnit, RegFile, and the top module being modified to accommodate this new operation. The Multiplier module was completely overhauled into the Accumulator module, which internally implements the old Combinational Multiplier module as part of its matrix multiplication logic.

The RegFile module required minimal updates. Because a singular matrix multiplication suboperation (for instance, C11 = A11 * B11 + A12 * B21) requires four terms, the file was updated to contain an array of four internal registers each of size 4-bits, matching the input size from ROM. Additionally, the two output wires were expanded to a total of four to allow the entire operation to execute at once. Two additional selectors, SA3 and SA4, were also added to ensure the proper values were assigned to the correct output variables as dictated by the FSM. These selectors, along with the DA variable (used to dictate which line in the register file is overwritten, also determined by the FSM), were lengthened to 2-bits wide to correspond with the number of registers.

The Accumulator module required minimal design overhead as it simply implements the aforementioned suboperation. Two combinational multipliers are instantiated to perform A11 * B11 and A12 * B21, with the two terms assigned to intermediate wires t0 and t1 (both of width 8). Lastly, t0 and t1 are summed to create the element of the output matrix, C11 (assigned to output variable p) which is then passed to the RAM module for storage.

Because the ControlUnit module housed the main FSM that dictates various inputs, outputs, and permissions throughout the system, it required significant changes to accommodate the more complex matrix multiplication logic. As the system reads the input matrix data directly from ROM, the rom_adr inputs were removed and replaced with the 2-bit wide read_sel input that allows output matrix data to be read (in row-major order, such that 00 = C11, 01 = C12, 10 = C21, 11 = C22). This decoding schema was also used for the 2-bit internal register elem which tracks the current element in the output matrix being calculated. Additionally, a 3-bit wide ram_adr input was added to dictate which line of RAM is overwritten when a new element is calculated, along with two new selectors (SA3 and SA4) used by the RegFile. Again, both DA and the selectors were extended to 2-bits to account for the RegFile containing 4 lines. 

The FSM is now made up of 7 states, S0_idle, S1_read_rom1, S2_read_rom2, S3_read_rom3, S4_read_rom4, S5_write_ram, and S6_read_ram. S0 is used primarily in the event of a reset, triggered by the active high rst signal (all states redirect to S0 when rst is high). S1-S4 each read a single value from ROM, with the MSB of elem determining which element of A to use and its LSB determining which element of B to use. Because A takes the first four lines of ROM, values read in S1 and S2 use rom_adr = {0, elem[1], 0} and {0, elem[1], 1} respectively. Likewise, as the last 4 lines of ROM represent the matrix B, values read in S3 and S4 use rom_adr = {1, 0 elem[0]} and {1, 1 elem[0]} respectively. In S5, the W_R signal is raised to allow a RAM line to be overwritten at ram_adr = {0, elem} (the MSB 0 is added because our RAM is still made up of 8 total lines, though we use only the first 4).  From this state, if elem is less than 3 (meaning all 4 values have yet to be written to RAM), the system returns to S1. If elem is greater than 3, it advances to S6, in which output matrix data is read to the 7SD. So long as the reset is not enabled, the system will remain in S6 indefinitely, displaying the value at ram_adr = {0, read_sel}, updatable by the board’s first 2 switches.

Lastly, the top module was updated to incorporate the new Accumulator module and to align the various input and output signals between updated modules. This required the addition/update of intermediate signal wires, like the various Control Unit output signals and other miscellaneous signals. 


3. Instructions for simulation and FPGA implementation

  Simulation: 

    a. Create a project in vivavdo containing all of these files.

    b. Select the desired testbench file and corresponding design file as the top modules.

    c. Run simulation and view waveform.

  FPGA implementation:

    a. Create a project in vivavdo containing all of these files.

    b. Select the top module (top.v) as the top module.

    c. Generate the bitstream and connect to FPGA board.

    d. Switches 0-1 represent the read selector to select which cell of the resultant matrix is displayed. The two matrices being multiplied are pre loading into ROM so there is no user input for the matricies on the board. 

5. Additional Soures

https://hilite.me/ - Used to format Appendix code in Lab Report
