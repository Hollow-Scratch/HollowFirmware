OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)
ENTRY(_start)

SECTIONS
{
	. = 0xf0000;

	.init : {
		KEEP(*(.init))
	}

	.text : {
		*(.text .text.*)
	}

	.rodata : {
		*(.rodata .rodata.*)
	}

	.data : {
		*(.data .data.*)
	}

	.bss (NOLOAD) : {
		*(.bss .bss.*)
		*(COMMON)
	}

	. = 0xffff0;

	.reset : {
		KEEP(*(.reset))
	}

	/DISCARD/ : {
		*(.note.gnu.property)
	}
}

ASSERT(_start == 0xf0000, "Invalid entry address")
ASSERT(SIZEOF(.reset) == 16, "Invalid reset size")
ASSERT(SIZEOF(.data) == 0, "Writable data requires RAM")
ASSERT(SIZEOF(.bss) == 0, "BSS requires RAM")
