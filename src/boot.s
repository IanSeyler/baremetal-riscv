.section .text
.globl _start

_start:

	# Disable interrupts during startup, OpenSBI hands off in S-mode
	csrw sie, zero			# Write to Control and Status Register
	csrw sip, zero
	csrw satp, zero

	# Set up stack (linker script must provide _stack_top)
	la sp, _stack_top

	# Clear BSS section
	la t0, _bss_start
	la t1, _bss_end

	# Skip BSS clearing if start >= end
	bgeu t0, t1, clear_bss_done

clear_bss:

	beq t0, t1, clear_bss_done	# Exit when we reach the end
	sd zero, 0(t0)			# Clear 8 bytes
	addi t0, t0, 8			# Move to next 8-byte boundary
	bltu t0, t1, clear_bss		# Continue if t0 < t1

clear_bss_done:

	# Initialize registers
	# Skip x0 (zero)
	li x1, 0			# AKA ra (Return Address) Saved by caller
	li x2, 0			# AKA sp (Stack Pointer) Saved by callee
	li x3, 0			# AKA gp (Global Pointer)
	li x4, 0			# AKA tp (Thread Pointer)
	li x5, 0			# AKA t0 (Temporary) Saved by caller
	li x6, 0			# AKA t1 (Temporary) Saved by caller
	li x7, 0			# AKA t2 (Temporary) Saved by caller
	li x8, 0			# AKA s0/fp (Saved Register/Frame Pointer) Saved by callee
	li x9, 0			# AKA s1 (Saved Register) Saved by callee
	li x10, 0			# AKA a0 (Argument/Return Value) Saved by caller
	li x11, 0			# AKA a1 (Argument/Return Value) Saved by caller
	li x12, 0			# AKA a2 (Argument) Saved by caller
	li x13, 0			# AKA a3 (Argument) Saved by caller
	li x14, 0			# AKA a4 (Argument) Saved by caller
	li x15, 0			# AKA a5 (Argument) Saved by caller
	li x16, 0			# AKA a6 (Argument) Saved by caller
	li x17, 0			# AKA a7 (Argument) Saved by caller
	li x18, 0			# AKA s2 (Saved Register) Saved by callee
	li x19, 0			# AKA s3 (Saved Register) Saved by callee
	li x20, 0			# AKA s4 (Saved Register) Saved by callee
	li x21, 0			# AKA s5 (Saved Register) Saved by callee
	li x22, 0			# AKA s6 (Saved Register) Saved by callee
	li x23, 0			# AKA s7 (Saved Register) Saved by callee
	li x24, 0			# AKA s8 (Saved Register) Saved by callee
	li x25, 0			# AKA s9 (Saved Register) Saved by callee
	li x26, 0			# AKA s10 (Saved Register) Saved by callee
	li x27, 0			# AKA s11 (Saved Register) Saved by callee
	li x28, 0			# AKA t3 (Temporary) Saved by caller
	li x29, 0			# AKA t4 (Temporary) Saved by caller
	li x30, 0			# AKA t5 (Temporary) Saved by caller
	li x31, 0			# AKA t6 (Temporary) Saved by caller

	# Write message to UART
	la a0, message			# Load message address into a0
	call uart_write			# Call uart_write function

	# Jump to kernel
	j kernel

message:
	.ascii "Hello, World!\n"

# uart8250
uart_write:
	# Initialize UART registers
	li a1, 0x10000000		# UART base address
	li a2, 0x10000005		# UART status register

	# Load message address from a0 into t0
	mv t0, a0			# Move argument (message address) into t0

	# Write message to UART
uart_write_loop:
	# Check if UART is ready to receive data
	lb t2, 0(a2)			# Load UART status into t2
	andi t2, t2, 0x20		# Check if UART is ready to receive data
	beqz t2, uart_write_loop	# If not ready, loop back to check again

	# Write byte to UART
	lb t1, 0(t0)			# Load byte from message into t1
	beqz t1, uart_write_done	# Check if byte is zero
	sb t1, 0(a1)			# Write byte to UART
	addi t0, t0, 1			# Increment message address
	j uart_write_loop		# Jump back to loop

uart_write_done:
	ret				# Return from function
