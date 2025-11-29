OUTDIR = out
TESTDIR = tests
SRCDIR = ./src/
SCRIPTDIR = scripts
synth = /mnt/c/Users/gakas/Onedrive/Documents/Scripts/Digital/synth.sh

VCD_FILE = $(OUTDIR)/output.vcd
DUMP = $(OUTDIR)/dump
HEX = $(OUTDIR)/test_script.hex
ELF = $(OUTDIR)/test_script.elf
OBJ = $(OUTDIR)/test_script.o
SRC_FILES = $(wildcard $(TESTDIR)/*.sv)
TESTBENCH_FILE = $(TESTDIR)/tb_core.sv
TESTFILE = $(TESTDIR)/test_script.c
LINKER = $(TESTDIR)/linker.ld

.PHONY: all clean

all: $(VCD_FILE)

$(VCD_FILE): $(SRC_FILES) $(DUMP)
	$(synth) -cr -I $(SRCDIR) -b tb_core -o $(OUTDIR)/core $(TESTBENCH_FILE)
	vvp $(OUTDIR)/core.out &

$(DUMP): $(HEX)
	python $(SCRIPTDIR)/hex_dump.py $(HEX)

$(HEX): $(ELF)
	riscv64-unknown-linux-gnu-objcopy -O ihex $(ELF) -D $(HEX)

$(ELF): $(LINKER) $(OBJ)
	riscv64-unknown-linux-gnu-ld -melf32lriscv -T$(LINKER) $(OBJ) -o $(ELF)

$(OBJ): $(TESTFILE)
	riscv64-unknown-linux-gnu-gcc -march=rv32i -c $(TESTFILE) -o $(OBJ) -march=rv32i -mabi=ilp32 -lgcc -lc

clean:
	rm -rf $(OUTDIR)/*
