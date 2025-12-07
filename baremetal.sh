#!/usr/bin/env bash

cmd=( qemu-system-riscv64
	-M virt

# RAM
	-m 256M

# Network
	-netdev socket,id=testnet1,listen=:1234
	-device virtio-net-pci,netdev=testnet1,mac=10:11:12:00:1A:F4

# Disk
#	-drive id=disk0,file="sys/baremetal_os.img",if=none,format=raw
#	-device virtio-blk,drive=disk0

# Misc
	-kernel bin/kernel.bin
	-serial stdio

# Debugging
	-monitor telnet:localhost:8086,server,nowait
	-no-reboot
	-no-shutdown
)

function baremetal_setup {
	mkdir bin
}

function baremetal_clean {
	rm -rf bin
}

function baremetal_build {
	baremetal_sys_check
	cd src
	riscv64-elf-as boot.s -o ../bin/boot.o
	riscv64-elf-as kernel.s -o ../bin/kernel.o
	cd ../bin
	riscv64-elf-ld -T ../src/linker.ld -o kernel.bin boot.o kernel.o
	cd ..
}

function baremetal_run {
	baremetal_sys_check
	cmd+=( -name "BareMetal RISC-V" )
	"${cmd[@]}" #execute the cmd string
}

function baremetal_bnr {
	baremetal_build
	baremetal_run
}

function baremetal_help {
	echo "BareMetal RISC-V Script"
	echo "Available commands:"
	echo "clean    - Clean the src and bin folders"
	echo "setup    - Clean and setup"
	echo "build    - Build source code"
	echo "run      - Run the software via QEMU"
	echo "bnr      - Build and run the software via QEMU"
}

function baremetal_sys_check {
	if [ ! -d bin ]; then
		echo "Files are missing. Please run './baremetal.sh setup' first."
		exit 1
	fi
}

if [ $# -eq 0 ]; then
	baremetal_help
elif [ $# -eq 1 ]; then
	if [ "$1" == "setup" ]; then
		baremetal_setup
	elif [ "$1" == "clean" ]; then
		baremetal_clean
	elif [ "$1" == "build" ]; then
		baremetal_build
	elif [ "$1" == "run" ]; then
		baremetal_run
	elif [ "$1" == "bnr" ]; then
		baremetal_bnr
	fi
fi
