IVERILOG ?= iverilog
VVP      ?= vvp
BUILD    := build
SIM      := $(BUILD)/soc_sim

SOURCES := \
	src/alu.v \
	src/forwarding_unit.v \
	src/pc.v \
	src/pipeline_control.v \
	src/pipeline_regs.v \
	src/register_file.v \
	src/ram.v \
	src/icache.v \
	src/slow_rom.v \
	src/mmio_decoder.v \
	src/gpio.v \
	src/pipelined_cpu.v \
	src/microcontroller_top.v \
	sim/soc_tb.v

.PHONY: all build run clean

all: run

build: $(SIM)

$(SIM): $(SOURCES) sim/program_lab8.bin
	mkdir -p $(BUILD)
	$(IVERILOG) -g2012 -Wall -s soc_tb -o $(SIM) $(SOURCES)

run: build
	$(VVP) $(SIM)

clean:
	rm -rf $(BUILD) soc.vcd
