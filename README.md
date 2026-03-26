# Pipelined-RISC-Processor-Verilog

This project was developed for the **Computer Architecture course (ENCS4370)** at **Birzeit University**.

## Project Overview

The goal of this project is to design and verify a **32-bit pipelined RISC processor** using Verilog HDL.

The processor implements a simplified Instruction Set Architecture (ISA) and is structured as a **5-stage pipeline**.

## Pipeline Stages

1. Instruction Fetch (IF)
2. Instruction Decode (ID)
3. Execute (EX)
4. Memory Access (MEM)
5. Write Back (WB)

## Processor Specifications

- 32-bit instruction and word size
- 16 general purpose registers (R0–R15)
- R15 used as the Program Counter (PC)
- Separate instruction and data memory
- Word-addressable memory

## Implemented Instructions

The processor supports several instructions including:

- OR
- ADD
- SUB
- CMP
- ORI
- ADDI
- LW
- SW
- LDW
- SDW
- BZ
- BGZ
- BLZ
- JR
- J
- CALL
