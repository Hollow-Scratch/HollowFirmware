

void main(void) {

	__asm__ volatile ("outb %b0, %w1"
	:
	: "a"('P'), "Nd"(0xe9));
}
