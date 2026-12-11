SPDX-FileCopyrightText: © 2024 Tiny Tapeout
SPDX-License-Identifier: Apache-2.0
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge

#Mensaje "ITA UPA en Morse, 1 bit por unidad (igual que en el Verilog)"
MORSE = ("101000" "111000" "101110000000"
         "1010111000" "10111011101000" "101110000000")

Patrones de 7 segmentos (bit0 = a ... bit6 = g)
SEG = {"I": 0b0110000, "t": 0b1111000, "A": 0b1110111,
       "U": 0b0111110, "P": 0b1110011}


def letra(idx):
    if idx < 6:
        return "I"
    if idx < 12:
        return "t"
    if idx < 24:
        return "A"
    if idx < 34:
        return "U"
    if idx < 48:
        return "P"
    return "A"
@cocotb.test()
async def test_morse_y_display(dut):
    dut._log.info("Start")

    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Reset con TURBO activo (ui_in[0] = 1): una unidad de Morse = 4 ciclos
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 1
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    # Solo uio[1:0] deben ser salidas (LED_ITA y LED_UPA)
    assert int(dut.uio_oe.value) == 0b00000011

    # Entramos a la mitad de la unidad 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)

    dut._log.info("Revisando el mensaje completo, dos vueltas")
       for vuelta in range(2):
        for idx in range(60):
            valor = int(dut.uo_out.value)
            morse = (valor >> 7) & 1
            seg = valor & 0x7F
            leds = int(dut.uio_out.value) & 0b11

            esperado_leds = 0b01 if idx in range(24) else 0b10

            assert morse == int(MORSE[idx]), f"Morse mal en idx={idx}"
            assert seg == SEG[letra(idx)], f"Letra mal en idx={idx}"
            assert leds == esperadoleds, f"LEDs mal en idx={idx}"

            # Avanzar una unidad (4 ciclos de reloj)
            for  in range(4):
                await FallingEdge(dut.clk)
