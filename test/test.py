# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

@cocotb.test()
async def test_cpu8(dut):
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Reset
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    dut.rst_n.value = 1

    # 1. LDI 5 (opcode 0x1, imm 0x5 -> 0x15)
    dut.ui_in.value = 0x15
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 5

    # 2. ADDI 3 (opcode 0x2, imm 0x3 -> 0x23) => acc = 8
    dut.ui_in.value = 0x23
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 8

    # 3. STA (0x60) -> R0 = 8, then ADDR (0x70) => acc = 16
    dut.ui_in.value = 0x60
    await ClockCycles(dut.clk, 1)
    dut.ui_in.value = 0x70
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 16

    # 4. IN (0x80) with uio_in = 0xAB => acc = 0xAB
    dut.uio_in.value = 0xAB
    dut.ui_in.value = 0x80
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 0xAB
