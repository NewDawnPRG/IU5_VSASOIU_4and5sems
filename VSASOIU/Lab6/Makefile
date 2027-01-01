IVERILOG = iverilog
VVP = vvp

SRC = src/alu.v \
      src/register_file.v \
      src/pc.v \
      src/rom.v \
      src/ram.v \
      src/pipeline_regs.v \
      src/forwarding_unit.v \
      src/pipeline_control.v \
      src/pipelined_cpu.v

TB = tb/pipeline_tb.v

.PHONY: all build run clean wave

all: run

build:
	mkdir -p sim
	$(IVERILOG) -g2012 -Wall -s pipeline_tb -o sim/pipe.vvp $(SRC) $(TB)

run: build
	cd sim && $(VVP) pipe.vvp

wave:
	gtkwave sim/pipeline.vcd

clean:
	rm -f sim/pipe.vvp sim/pipeline.vcd