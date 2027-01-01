LABORATORY WORK 8 - MMIO / GPIO, variant 10

Memory map (8-bit DATA address):
  0x00..0x7F : 128 x 32-bit RAM words
  0x80..0xFF : GPIO peripheral
  GPIO read  : {24'b0, switches[7:0]}
  GPIO write : leds[7:0] <= data_in[7:0]

Instruction address / PC remains 10-bit. The data address is separately
truncated to 8 bits to implement the address map specified by variant 10.

Firmware (sim/program_lab8.bin):
  0: LDI      R1, 0x80       ; GPIO base address
  1: LOAD_RI  R2, [R1 + 0]   ; read switches
  2: STORE_RI R2, [R1 + 0]   ; write the value to LEDs
  3: JMP      1              ; repeat

The ISA used in the supplied CPU has no conditional branch instruction JZ.
Therefore the firmware uses a continuous input-to-output loop instead of the
conditional 0xAA example shown in the lab handout.

Build and run from the project root (requires Icarus Verilog):
  make

To remove generated simulation files:
  make clean

The testbench changes the switch input to 0xF0 and then 0x3C and waits for the
LED output to follow each value.
