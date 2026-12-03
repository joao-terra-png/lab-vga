###################################################################
# Lab 10 - RISC-V multiciclo (LB/SB) + VGA na placa DE0-CV
#
#   make           -> monta riscv.asm, gera riscv.hex e simula
#   make program   -> tudo acima + sintetiza no Quartus + grava a placa
#   make fpga      -> so sintetiza (gera project.sof), sem gravar
#   make clean     -> apaga tudo que foi gerado
###################################################################

ASM ?= riscv.asm

# ---- Toolchain RISC-V: usa a que estiver instalada ----
ifneq ($(shell which riscv64-unknown-elf-as 2>/dev/null),)
CROSS = riscv64-unknown-elf
else
CROSS = riscv64-linux-gnu
endif
AS      = $(CROSS)-as
LD      = $(CROSS)-ld
OBJCOPY = $(CROSS)-objcopy
OBJDUMP = $(CROSS)-objdump

# ---- Quartus: usa o do PATH ou procura nas pastas de sempre ----
ifeq ($(shell which quartus_sh 2>/dev/null),)
QUARTUS_PATH ?= $(dir $(firstword $(wildcard \
  /opt/intelFPGA*/*/quartus/bin/quartus_sh \
  /var/local/intelFPGA*/*/quartus/bin/quartus_sh \
  /opt/altera*/*/quartus/bin/quartus_sh \
  $(HOME)/intelFPGA*/*/quartus/bin/quartus_sh)))
endif

# ---- Placa DE0-CV ----
FAMILY    = "Cyclone V"
BOARDFILE = DE0_CV.qsf
PROJECT   = project

# Arquivos de hardware (o testbench NAO vai para a placa)
HW_SRCS = top.sv riscvmulti.sv mem.sv vga.sv power_on_reset.sv dec7seg.sv

###################################################################
# Software + simulacao
###################################################################
all: riscv.hex riscv.lst simul

riscv.o: $(ASM)
	$(AS) -march=rv32i -o $@ $<

riscv.elf: riscv.o riscv.ld
	$(LD) -m elf32lriscv -T riscv.ld -o $@ $<

riscv.hex: riscv.elf
	$(OBJCOPY) -O verilog --verilog-data-width=4 $< $@

riscv.lst: riscv.elf
	$(OBJDUMP) -D $< > $@

simul: riscv.hex $(HW_SRCS) testbench.sv
	iverilog -DSIM -g2012 -o sim.out $(HW_SRCS) testbench.sv
	vvp sim.out | tail -5

###################################################################
# FPGA (Quartus)
###################################################################
$(PROJECT).qsf: $(BOARDFILE)
	rm -f $(PROJECT).qpf $(PROJECT).qsf
	$(QUARTUS_PATH)quartus_sh --prepare -f $(FAMILY) -t top $(PROJECT)
	cat $(BOARDFILE) >> $(PROJECT).qsf
	echo "set_global_assignment -name PROJECT_OUTPUT_DIRECTORY ." >> $(PROJECT).qsf
	for f in $(HW_SRCS); do echo "set_global_assignment -name SYSTEMVERILOG_FILE $$f" >> $(PROJECT).qsf; done

$(PROJECT).sof: $(PROJECT).qsf $(HW_SRCS) riscv.hex
	$(QUARTUS_PATH)quartus_sh --flow compile $(PROJECT)

fpga: $(PROJECT).sof

program: $(PROJECT).sof
	$(QUARTUS_PATH)quartus_pgm --no_banner --mode=jtag -o "P;$(PROJECT).sof"

clean:
	rm -rf riscv.o riscv.elf riscv.hex riscv.lst *.out dump.vcd \
	       $(PROJECT).* db incremental_db output_files *.rpt *.summary \
	       *.smsg *.pin *.jdi *.sld *.done *.chg smart.log

.PHONY: all simul fpga program clean
