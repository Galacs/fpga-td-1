import random

import cocotb
from cocotb.triggers import Timer

# Number of random bit periods to simulate.
N_CYCLES = 64
# h1 period = 2 * HALF_PERIOD_NS = 10 ns.
HALF_PERIOD_NS = 5


@cocotb.test()
async def test_nrzi_random(dut):
    """Drive random data on h1; log the output but do not check it."""
    rng = random.Random(0xC0FFEE)  # fixed seed -> reproducible waveform

    dut.h1.value = 0
    dut.d.value = 0
    await Timer(HALF_PERIOD_NS, unit="ns")

    for i in range(N_CYCLES):
        # Bit boundary: raise h1, then set the data shortly after it so d is
        # stable for the rest of the bit period.
        dut.h1.value = 1
        await Timer(1, unit="ns")
        d = rng.randint(0, 1)
        dut.d.value = d
        await Timer(HALF_PERIOD_NS - 1, unit="ns")

        # Middle of h1 period: bring h1 low and record the current output.
        dut.h1.value = 0
        got = int(dut.dehors.value)
        dut._log.info(f"cycle {i}: d={d} -> dehors={got:02b}")
        await Timer(HALF_PERIOD_NS, unit="ns")

    dut._log.info(f"random stimulus finished after {N_CYCLES} cycles")
