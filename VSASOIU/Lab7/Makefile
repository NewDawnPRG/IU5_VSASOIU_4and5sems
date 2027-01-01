
IVERILOG = iverilog
VVP = vvp
GTKWAVE = gtkwave

SRC_DIR = src
TB_DIR = tb
SIM_DIR = sim

TARGET = $(SIM_DIR)/cache.vvp
TB = $(TB_DIR)/cache_tb.v

SOURCES = $(wildcard $(SRC_DIR)/*.v)

.PHONY: all compile run wave clean

all: run

compile:
	mkdir -p $(SIM_DIR)
	$(IVERILOG) -g2012 -Wall -s cache_tb -o $(TARGET) $(SOURCES) $(TB)

run: compile
	$(VVP) $(TARGET)

wave:
	$(GTKWAVE) system_cache.vcd

clean:
	rm -f $(TARGET) system_cache.vcd
