### Table of Contents

- [Prerequisites](#prerequisites)
- [Initial configuration](#initial-configuration)


# Prerequisites

The script in this repo depends on macOS is also supported to build and test the OS, as well as the Assembly applications, if you are using [Homebrew](https://brew.sh).

- riscv64-elf-as - Assembler
- [QEMU](https://www.qemu.org) - Emulator

In macOS via Homebrew this can be completed with the following command:

	brew install riscv64-elf-binutils


# Initial configuration

	./baremetal.sh setup


# Building

	./baremetal.sh build


# Running

	./baremetal.sh run


// EOF