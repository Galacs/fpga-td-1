import cocotb
from cocotb.triggers import Timer

# (d, expected dehors) - same vectors as the VHDL bench, plus repeated inputs
VECTORS = [
    (1, 0b10),
    (0, 0b00),
    (1, 0b10),
    (1, 0b10),   # d unchanged -> output must not toggle
    (0, 0b00),
    (0, 0b00),   # d unchanged -> output must not toggle
    (1, 0b10),
    (0, 0b00),
]


@cocotb.test()
async def test_nrz(dut):
    """Drive d, check dehors 10 ns later."""
    dut._log.info("Hello, nrz!")

    for i, (d, expected) in enumerate(VECTORS):
        dut.d.value = d
        await Timer(10, unit="ns")

        got = int(dut.dehors.value)
        dut._log.info(f"vector {i}: d={d} -> dehors={got:02b}")
        assert got == expected, (
            f"vector {i}: expected {expected:02b}, got {got:02b}"
        )
