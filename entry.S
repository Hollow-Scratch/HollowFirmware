/* SPDX-License-Identifier: MIT */
/* Copyright (c) 2026 hollow */

.intel_syntax noprefix
.code16
.section .init, "ax"
.global _start

_start:
	cli
	xor ax, ax

	mov ds, ax
	mov ss, ax
	mov sp, 0x7c00

	mov es, ax
	mov fs, ax
	mov gs, ax

	data32 lgdt cs:[gdtr - _start]

	mov eax, cr0
	and eax, ~((1 << 30) | (1 << 29))
	or eax, (1 << 0)
	mov cr0, eax

	data32 ljmp 0x08:protected_mode_entry

.code32

protected_mode_entry:

	mov ax, 0x10
	mov ds, ax
	mov ss, ax

	mov esp, 0x7c00

	mov es, ax
	mov fs, ax
	mov gs, ax
	
	cld

	call main


.hang:
	hlt
	jmp .hang

gdt_start:
	.quad 0x0000000000000000
	.quad 0x00cf9b000000ffff
	.quad 0x00cf93000000ffff
gdt_end:

gdtr:
	.word gdt_end - gdt_start - 1
	.long gdt_start

.code16

.section .reset, "ax"
	ljmp 0xf000, 0x0000

.org 16, 0xff

.section .note.GNU-stack, "", @progbits
