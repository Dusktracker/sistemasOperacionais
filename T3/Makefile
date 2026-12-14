MANCHA    ?= ../mancha-master-288f6bad318e970e154af9aa751a43cabe95e96f
MCC       = $(MANCHA)/compilador_c/bin/mcc
MONTADOR  = $(MANCHA)/simulador_completo/bin/montador
SIMULADOR = $(MANCHA)/simulador_completo/bin/simulador
BIOS      = $(MANCHA)/bios_mancha/src/bios.asm

PROGS = init worker pai teste_escrita teste_pagina varre
all: so.mob disco.img

mkdisco: mkdisco.c
	gcc -o mkdisco mkdisco.c

%.asm: %.c so.h libso.h config.h
	$(MCC) $< -o $@

%.mob: %.asm crt0.asm libso.asm ulib.asm
	$(MONTADOR) crt0.asm libso.asm ulib.asm $< -o $@

disco.img: mkdisco $(addsuffix .mob,$(PROGS))
	./mkdisco disco.img $(addsuffix .mob,$(PROGS))

so.mob: $(BIOS) ponte.asm so.asm fim.asm
	$(MONTADOR) $(BIOS) ponte.asm so.asm fim.asm -o so.mob

run: all
	$(SIMULADOR) so.mob -D disco.img

report:
	python3 report.py

clean:
	rm -f *.asm.tmp so.asm libso.asm $(addsuffix .asm,$(PROGS)) *.mob disco.img mkdisco

.PHONY: all run report clean
