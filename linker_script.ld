MEMORY {
	IRAM(rwx) : ORIGIN = 0x40080000, LENGTH = 0x20000
	DRAM(rwx) : ORIGIN = 0x3FFAE000, LENGTH = 0x32000
}

SECTIONS {
	.literal : { *(.literal) *(.literal.*) } > IRAM
	.text : { *(.text) *(.text.*) } > IRAM
	.data   : { *(.data)   *(.data.*)   } > DRAM
	.rodata : { *(.rodata) *(.rodata.*) } > DRAM
	.bss    : { *(.bss) *(.bss.*) *(COMMON) } > DRAM
}

PROVIDE(_stack_top = ORIGIN(DRAM) + LENGTH(DRAM));

ENTRY(_start)
