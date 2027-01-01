IVERILOG = iverilog
VVP = vvp

SRC = src/alu.v \
      src/register_file.v \
      src/datapath.v \
      src/control_unit.v \
      src/pc.v \
      src/rom.v \
      src/ram.v \
      src/cpu_top.v

TB = tb/system_tb.v

.PHONY: all build run clean

all: run

build:
	mkdir -p sim
	$(IVERILOG) -g2012 -Wall -s system_tb -o sim/soc.vvp $(SRC) $(TB)

run: build
	cd sim && $(VVP) soc.vvp

clean:
	rm -f sim/soc.vvp sim/system.vcd