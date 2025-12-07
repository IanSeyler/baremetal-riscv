.section .text
.globl kernel

kernel:
# Write message to UART
	la a0, message			# Load message address into a0
	call uart_write			# Call uart_write function

hang:
	wfi				# wait for interrupt
	j hang				# jump to hang if an interrupt occurs

message:
	.ascii "asd, l!\n"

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
