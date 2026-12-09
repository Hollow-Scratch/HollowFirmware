# SPDX-License-Identifier: MIT
# Copyright (c) 2026 hollow

.DEFAULT_GOAL := all

CC      := gcc
AS      := as
LD      := ld
OBJCOPY := objcopy
QEMU    := qemu-system-x86_64

TARGET  := firmware
OBJECTS := entry.o main.o

CFLAGS := -m32 -std=c23 -ffreestanding -fno-pic -fno-pie -fno-stack-protector -fno-unwind-tables -fno-asynchronous-unwind-tables -mgeneral-regs-only -Wall -Wextra -Wpedantic -Og -g3
ASFLAGS := --32 -g
LDFLAGS := -m elf_i386 -T linker.lds

QEMUFLAGS := -bios $(TARGET).bin -display none -debugcon stdio -serial none -monitor none -no-reboot -no-shutdown

.PHONY: all run debug clean

.DELETE_ON_ERROR:

all: $(TARGET).bin

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary --gap-fill 0xff $< $@
	@test "$$(stat -c %s $@)" -eq 65536 || \
		{ echo "Invalid firmware size"; exit 1; }

$(TARGET).elf: $(OBJECTS) linker.lds
	$(LD) $(LDFLAGS) $(OBJECTS) -o $@

%.o: %.S
	$(AS) $(ASFLAGS) $< -o $@

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

run: $(TARGET).bin
	$(QEMU) $(QEMUFLAGS)

debug: $(TARGET).bin
	$(QEMU) $(QEMUFLAGS) -s -S -d int,cpu_reset,guest_errors -D qemu.log

clean:
	rm -f $(OBJECTS) $(TARGET).elf $(TARGET).bin qemu.log
