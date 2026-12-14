# Assignment 1: Numeric Data Inspector

## A. Project Overview

This assignment covers the basics of x86-64 assembly in NASM (Intel) syntax: data declaration, register and memory operations, integer arithmetic and two's complement.

The purpose of the Numeric Data Inspector is to show how values of different sizes are stored in memory and how the processor works with them through registers. The program has no console input or output. Its results are inspected with the SASM debugger.

Implemented functionality:

- declaration of byte, word, doubleword and quadword variables and one constant;
- loading values into 64-bit registers with `MOV` and `MOVZX`;
- storing register values into `.bss` variables and checking them against the originals;
- addition, subtraction, signed multiplication and unsigned division;
- one signed operation with a negative number.

## B. Environment and Program Structure

| Component | Value |
|---|---|
| IDE | SASM |
| Assembler | NASM, Intel syntax |
| Mode | x86-64 |
| Build and run | macOS (Apple Silicon), macho64, Clang |
| Debugger | SASM debugger (GDB), x86-64 |

Program sections:

- `section .data` holds initialized variables. Their values are part of the executable file.
- `section .bss` reserves space for uninitialized variables. The memory is filled with zeros when the program is loaded.
- `section .text` holds the instructions.

`global main` makes the label `main` visible to the linker, and `main:` marks the first instruction of the program. The C runtime calls `main`, and `ret` returns control to it. The macOS linker expects `_main`, so the assembler option `--gprefix _` is used.

In the System V calling convention `rbx`, `rbp` and `r12`-`r15` are callee-saved, so `main` pushes them at the start and pops them in reverse order before `ret`. `default rel` makes memory references relative to the instruction pointer.

Registers are the small and fast storage inside the CPU where all the calculations happen. Memory holds the variables. A value is loaded from memory into a register, processed, and then stored back.

Register use in this program:

| Registers | Content at the final breakpoint |
|---|---|
| r8, r9, r10, r11 | byte, word, dword and qword values |
| r12, r13 | first_number, second_number |
| rbx, rcx | sum, difference |
| rsi, rdi | quotient, remainder |
| r14, r15 | signed result, product |

## C. Data Representation

### Declared data

| Name | Directive | Size (bytes) | Hex | Decimal |
|---|---|---|---|---|
| byte_value | db | 1 | 0x2A | 42 |
| word_value | dw | 2 | 0x1234 | 4660 |
| dword_value | dd | 4 | 0x12345678 | 305419896 |
| qword_value | dq | 8 | 0x1122334455667788 | 1234605616436508552 |
| first_number | dq | 8 | 0x7D | 125 |
| second_number | dq | 8 | 0x08 | 8 |
| signed_number | dq | 8 | 0xFFFFFFFFFFFFFFDB | -37 |

`db`, `dw`, `dd` and `dq` mean define byte, word, doubleword and quadword. They reserve 1, 2, 4 and 8 bytes and give them an initial value.

A variable such as `first_number` has an address in memory and its content can change while the program runs. A constant such as `MULTIPLIER equ 3` has no address and takes no memory: NASM replaces the name with `3` during assembly. The program uses it in `imul rax, r12, MULTIPLIER`, which gives 375.

### Binary and hexadecimal form

| Value | Hex | Binary |
|---|---|---|
| 42 | 0x2A | 0010 1010 |
| 4660 | 0x1234 | 0001 0010 0011 0100 |
| 305419896 | 0x12345678 | 0001 0010 0011 0100 0101 0110 0111 1000 |
| 125 | 0x7D | 0111 1101 |
| 8 | 0x08 | 0000 1000 |
| 1234605616436508552 | 0x1122334455667788 | 0001 0001 0010 0010 0011 0011 0100 0100 0101 0101 0110 0110 0111 0111 1000 1000 |
| -37 | 0xFFFFFFFFFFFFFFDB | 56 ones followed by 1101 1011 |

### Signed integers

Negative numbers are stored in two's complement. For -37, shown with 8 bits:

```
 37          0010 0101
 invert      1101 1010
 add 1       1101 1011   (0xDB)
```

In 64 bits the upper bits are filled with ones: `0xFFFFFFFFFFFFFFDB`. Adding 8 gives `0xFFFFFFFFFFFFFFE3`, which is -29.

### Little-endian layout of qword_value

`qword_value = 0x1122334455667788` is stored with the least significant byte at the lowest address:

| Offset | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

The last row of the memory screenshot shows the same order.

## D. Implementation and Results

### Data transfer

| Instruction | Use |
|---|---|
| `movzx rax, byte [byte_value]` | reads 1 byte and fills the other 56 bits with zeros |
| `movzx rax, word [word_value]` | reads 2 bytes and fills the other 48 bits with zeros |
| `mov r10d, dword [dword_value]` | writing a 32-bit register clears the upper 32 bits |
| `mov r11, qword [qword_value]` | copies all 8 bytes |
| `mov byte [stored_byte], r8b` | stores the lowest byte of r8 in memory |

A register operand (`r8`) is a value inside the CPU. A memory operand (`[stored_byte]`) is the content at an address, written in square brackets. x86-64 does not allow `mov` from memory to memory, so every copy goes through a register.

After storing, the program compares each stored value with its original using `cmp` and `jne`. `match_flag` becomes 1 only if all six pairs are equal.

### Arithmetic

| Operation | Instruction | Note |
|---|---|---|
| Addition | `add rax, r13` | 125 + 8 |
| Subtraction | `sub rax, r13` | 125 - 8 |
| Multiplication | `imul rax, r13` | 125 * 8 |
| Division | `div r13` | divides RDX:RAX, so RDX is cleared first with `xor edx, edx`; quotient goes to RAX, remainder to RDX |
| Signed addition | `add rax, r13` | -37 + 8 |

### Results

| Operation | Variable | Expected | Actual |
|---|---|---|---|
| Addition | sum_result | 133 | 133 |
| Subtraction | difference_result | 117 | 117 |
| Multiplication | product_result | 1000 | 1000 |
| Division, quotient | quotient_result | 15 | 15 |
| Division, remainder | remainder_result | 5 | 5 |
| Signed addition | signed_result | -29 | -29 |
| Constant multiplication | scaled_result | 375 | 375 |
| Stored values check | match_flag | 1 | 1 |

### Screenshots

SASM build settings:

![SASM settings](docs/screenshots/01_mac_sasm_settings.png)

Successful build and run:

![Build and run](docs/screenshots/02_mac_build_and_run.png)

![Code and run](docs/screenshots/03_mac_code_and_run.png)

Registers at the final breakpoint:

![Registers](docs/screenshots/04_registers.png)

Memory at the final breakpoint:

![Memory](docs/screenshots/05_memory.png)

## E. Instructions to Assemble and Run

1. Install SASM and NASM.
2. Open the SASM settings, tab `Build`, choose mode **x64** and assembler **NASM**.
3. On macOS add `--gprefix _` at the end of the assembler options.
4. Open `src/numeric_inspector.asm` and use `Build and run`.
5. To debug on an x86-64 system, set a breakpoint on the line `pop r15` and press `F5`. If the program stops at the first line, press `F5` again.
6. Turn on `Debug` > `Show registers` (`Ctrl+R`) and `Debug` > `Show memory` (`Ctrl+M`).
7. In the memory window add variable names and choose the type and size. For the little-endian view add `qword_value` with type Hex, size b, array size 8.

Command line, macOS:

```
nasm -f macho64 --gprefix _ src/numeric_inspector.asm -o numeric_inspector.o
clang -arch x86_64 numeric_inspector.o -o numeric_inspector.out
./numeric_inspector.out
```

## Data Representation Analysis

**1. What is the difference between binary, decimal and hexadecimal?**
Binary has base 2 (digits 0 and 1), decimal has base 10 (0-9) and hexadecimal has base 16 (0-9, A-F). Hardware works in binary, people usually count in decimal, and hexadecimal is a short way to write binary because one hex digit equals four bits.

**2. Convert 42 to binary and hexadecimal.**
42 = 32 + 8 + 2, so it is `101010` in binary and `0x2A` in hexadecimal.

**3. How many bits are in a byte, word, doubleword and quadword?**
8, 16, 32 and 64 bits.

**4. What is the difference between signed and unsigned integers?**
Unsigned integers are zero or positive. With 8 bits the range is 0 to 255. Signed integers can also be negative, and the range with 8 bits is -128 to 127. The bits in memory are the same; the instructions and the programmer decide how to read them.

**5. How is a negative integer represented in two's complement?**
Take the binary form of the positive number, invert all bits and add 1. The highest bit of a negative number is 1.

**6. Why does x86-64 use little-endian byte order?**
It was inherited from earlier Intel processors and kept for compatibility. It also means that the low part of a value starts at the same address for every operand size. `qword_value` = `0x1122334455667788` lies in memory as `88 77 66 55 44 33 22 11`.

**7. What is the difference between a register and a memory location?**
A register is inside the CPU, is very fast, has a name and there are only a few of them. A memory location is in RAM, is slower, is found by its address and there are very many of them.

**8. What happens when a value is loaded into a 64-bit register with MOVZX?**
The smaller value goes into the low bits of the register and all higher bits become zero.

**9. What is the difference between MOV and MOVZX?**
`MOV` copies between operands of the same size. `MOVZX` copies a smaller source into a larger register and extends it with zeros. A 32-bit `MOV` is a special case that also clears the upper half of the 64-bit register.

**10. What is the role of the instruction pointer and general-purpose registers?**
The instruction pointer (RIP) holds the address of the next instruction. The CPU fetches it, decodes it, executes it and moves RIP forward, and jumps change RIP. General-purpose registers hold the operands, addresses and results used by the instructions.

## F. Reflection

In assembly every step has to be written explicitly. Unlike high-level languages, assembly requires explicit control over registers, memory addresses, operand sizes, and processor instructions. A value has no type by itself: the operand size (`byte`, `word`, `dword`, `qword`) and the instruction decide how it is read. Even a simple division needs RDX cleared, the dividend in RAX, and two different registers for the quotient and the remainder.

The main difficulties were small details. The macOS linker could not find `main` without the `_` prefix, the program crashed at exit until the callee-saved registers were restored, and the memory window showed wrong numbers until the size of each variable was set correctly.
