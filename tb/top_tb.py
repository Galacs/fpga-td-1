import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer

# selector -> internal encoder output signal name
SELECTORS = [
    (0b000, "nrz_A"),
    (0b001, "nrzi_A"),
    (0b010, "ami_A"),
    (0b011, "fm_A"),
    (0b100, "man_A"),
]

# (A1,A0) -> transmitted level
CODE_TO_LEVEL = {
    0b00: "0",
    0b01: "0",
    0b10: "+",
    0b11: "-",
}

# Required voltage levels for each encoder.
REQUIRED_LEVELS = {
    "nrz_A": {"+", "0"},
    "nrzi_A": {"+", "0"},
    "ami_A": {"+", "0", "-"},
    "fm_A": {"+", "-"},
    "man_A": {"+", "-"},
}

# Number of h2 falling edges to sample for each selector (2 per h1 bit).
N_SAMPLES = 256

# Number of cycles used for the per-encoder behaviour checks.
NRZ_H2_CYCLES = 128
NRZI_BITS = 64
AMI_BITS = 64
FM_H2_CYCLES = 128
MAN_H2_CYCLES = 128


async def _clock_gen(dut):
    """50 MHz board clock for the PLL input (the simulation PLL is free-running)."""
    while True:
        dut.clk.value = 1
        await Timer(10, unit="ns")
        dut.clk.value = 0
        await Timer(10, unit="ns")


def _resolve(dut, name):
    """Resolve an internal VHDL signal, accepting either case."""
    for candidate in (name, name.lower()):
        try:
            return getattr(dut, candidate)
        except AttributeError:
            pass
    raise AttributeError(f"cannot find internal signal {name!r}")


async def _check_nrz(dut, h2, D, nrz):
    """NRZ output must be exactly (D & '0') at all times."""
    dut.sels.value = 0b000
    await Timer(80, unit="ns")

    for _ in range(NRZ_H2_CYCLES):
        await FallingEdge(h2)
        await Timer(1, unit="ns")
        dval = int(D.value)
        assert int(nrz.value) == (0b10 if dval else 0b00)

        await RisingEdge(h2)
        await Timer(1, unit="ns")
        dval = int(D.value)
        assert int(nrz.value) == (0b10 if dval else 0b00)


async def _check_nrzi(dut, h1, D, nrzi):
    """NRZI toggles at the middle of h1 for d='0' and holds for d='1'."""
    dut.sels.value = 0b001
    await Timer(80, unit="ns")

    # Establish a baseline just after the middle of an h1 period.
    await FallingEdge(h1)
    await Timer(1, unit="ns")
    prev = int(nrzi.value)
    assert prev in (0b00, 0b10)

    for _ in range(NRZI_BITS):
        # No transition at the bit boundary / rising edge of h1.
        await RisingEdge(h1)
        await Timer(1, unit="ns")
        assert int(nrzi.value) == prev

        # Transition at the centre (falling edge) of h1 when d='0'.
        await FallingEdge(h1)
        await Timer(1, unit="ns")
        dval = int(D.value)
        expected = prev ^ (0b10 if dval == 0 else 0b00)
        got = int(nrzi.value)
        assert got == expected
        prev = got


async def _check_ami(dut, h1, D, ami):
    """AMI: zero -> 00, marks alternate between 10 (+V) and 11 (-V)."""
    dut.sels.value = 0b010
    await Timer(80, unit="ns")

    # Reset AMI to a known state (c_prev = '0'), then release after an h1
    # falling edge so the next rising edge uses the sampled data value.
    # The board reset is active-low while AMI's rst port is active-high.
    dut.rst.value = 0
    await FallingEdge(h1)
    await Timer(1, unit="ns")
    dut.rst.value = 1

    c_prev = 0
    d_next = int(D.value)

    for _ in range(AMI_BITS):
        await RisingEdge(h1)
        await Timer(1, unit="ns")

        if d_next == 0:
            expected = 0b00
        else:
            expected = 0b10 if c_prev == 0 else 0b11

        got = int(ami.value)
        assert got == expected, (
            f"AMI: d={d_next}, previous mark sign={c_prev}, "
            f"expected {expected:02b}, got {got:02b}"
        )

        if d_next == 1:
            c_prev ^= 1

        await FallingEdge(h1)
        await Timer(1, unit="ns")
        d_next = int(D.value)


async def _check_fm(dut, h2, D, fm):
    """FM: d='0' toggles every h2; d='1' toggles every two h2 periods."""
    dut.sels.value = 0b011
    await Timer(80, unit="ns")

    # Reset FM to a known state, then release after an h2 falling edge.
    # The board reset is active-low while FM's rst port is active-high.
    dut.rst.value = 0
    await FallingEdge(h2)
    await Timer(1, unit="ns")
    dut.rst.value = 1

    a0 = 1
    c_prev = 0
    s_data = 0
    d_before = int(D.value)

    for _ in range(FM_H2_CYCLES):
        await RisingEdge(h2)
        await Timer(1, unit="ns")

        if c_prev == 0:
            a0 = 1 - a0
            s_data = d_before
            c_prev = 1
        else:
            if s_data == 0:
                a0 = 1 - a0
            c_prev = 0

        expected = 0b10 | a0
        got = int(fm.value)
        assert got == expected, (
            f"FM: sampled data={s_data}, expected {expected:02b}, got {got:02b}"
        )

        await FallingEdge(h2)
        await Timer(1, unit="ns")
        assert int(fm.value) == expected
        d_before = int(D.value)


async def _check_manchester(dut, h2, h1, D, man):
    """Manchester: A0 = not(h1 xor d), A1 = '1'."""
    dut.sels.value = 0b100
    await Timer(80, unit="ns")

    await FallingEdge(h2)
    await Timer(1, unit="ns")

    for _ in range(MAN_H2_CYCLES):
        h1_before = int(h1.value)
        d_before = int(D.value)

        await RisingEdge(h2)
        await Timer(1, unit="ns")

        expected = 0b10 | (1 if h1_before == d_before else 0)
        got = int(man.value)
        assert got == expected, (
            f"Manchester: h1={h1_before}, d={d_before}, "
            f"expected {expected:02b}, got {got:02b}"
        )

        await FallingEdge(h2)
        await Timer(1, unit="ns")
        assert int(man.value) == expected


async def _check_clock_mux(dut):
    """Check the binary nclk_mux_sel decoding and DCS clock routing."""
    base_sel = _resolve(dut, "base_mux_sel")
    pll_sel = _resolve(dut, "pll_mux_sel")
    clk_i = _resolve(dut, "clk_i")

    sources = {
        "clk_1hz": _resolve(dut, "clk_1hz"),
        "clk_4hz": _resolve(dut, "clk_4hz"),
        "clk_100": _resolve(dut, "pll_clk0"),
        "clk_200": _resolve(dut, "pll_clk1"),
        "clk_400": _resolve(dut, "pll_clk2"),
        "clk_800": _resolve(dut, "pll_clk3"),
    }

    cases = [
        (0,  0b0001, 0b0001, "clk_1hz"),
        (1,  0b0010, 0b0001, "clk_4hz"),
        (2,  0b0100, 0b0001, "clk_100"),
        (3,  0b0100, 0b0010, "clk_200"),
        (4,  0b0100, 0b0100, "clk_400"),
        (5,  0b0100, 0b1000, "clk_800"),
        (6,  0b0001, 0b0001, "clk_1hz"),
        (15, 0b0001, 0b0001, "clk_1hz"),
    ]

    for code, expected_base, expected_pll, source_name in cases:
        dut.nclk_mux_sel.value = code
        await Timer(2, unit="ns")

        assert int(base_sel.value) == expected_base, (
            f"nclk_mux_sel={code}: base_mux_sel={int(base_sel.value):04b}, "
            f"expected {expected_base:04b}"
        )
        assert int(pll_sel.value) == expected_pll, (
            f"nclk_mux_sel={code}: pll_mux_sel={int(pll_sel.value):04b}, "
            f"expected {expected_pll:04b}"
        )
        assert int(clk_i.value) == int(sources[source_name].value), (
            f"nclk_mux_sel={code}: clk_i does not follow {source_name}"
        )

    dut.nclk_mux_sel.value = 2
    dut._log.info("Clock mux selection checks passed")


@cocotb.test()
async def test_top_encoder_selection_and_levels(dut):
    """Check selector mapping, voltage levels and encoder behaviour."""
    dut.clk.value = 0
    dut.sels.value = 0
    dut.nclk_mux_sel.value = 2  # select PLL clkout0 for the encoder tests
    dut.rst.value = 0  # board reset is active-low

    await Timer(5, unit="ns")
    cocotb.start_soon(_clock_gen(dut))

    # Hold reset long enough for several h1 periods, then release it.
    await Timer(200, unit="ns")
    dut.rst.value = 1
    await Timer(200, unit="ns")

    h1 = dut.h1_clk_led
    h2 = dut.h2_clk_led
    D = _resolve(dut, "D")
    leds_i = _resolve(dut, "leds_i")
    encoders = {name: _resolve(dut, name) for _, name in SELECTORS}

    for sel, name in SELECTORS:
        dut.sels.value = sel
        await Timer(80, unit="ns")  # let the combinational mux settle

        seen_levels = set()
        seen_codes = set()

        for _ in range(N_SAMPLES):
            # h2 falling edge is away from all active clock edges, so every
            # encoder output is stable at this point.
            await FallingEdge(h2)

            selected = int(leds_i.value)
            encoder_value = int(encoders[name].value)

            assert selected == encoder_value, (
                f"sel={sel:03b}: leds_i={selected:02b} but {name}={encoder_value:02b}"
            )
            assert int(dut.leds.value) == ((~selected) & 0b11), (
                f"sel={sel:03b}: top leds should be the inverse of leds_i"
            )

            level = CODE_TO_LEVEL[selected]
            assert level in REQUIRED_LEVELS[name], (
                f"sel={sel:03b} ({name}): unexpected level {level} "
                f"from code {selected:02b}"
            )
            seen_levels.add(level)
            seen_codes.add(selected)

        dut._log.info(
            f"sel={sel:03b} -> {name}: levels={sorted(seen_levels)} "
            f"codes={[f'{c:02b}' for c in sorted(seen_codes)]}"
        )

        assert seen_levels == REQUIRED_LEVELS[name], (
            f"sel={sel:03b} ({name}): expected levels "
            f"{sorted(REQUIRED_LEVELS[name])}, saw {sorted(seen_levels)}"
        )

    # Now verify the actual encoding behaviour of each block.
    await _check_nrz(dut, h2, D, encoders["nrz_A"])
    await _check_nrzi(dut, h1, D, encoders["nrzi_A"])
    await _check_ami(dut, h1, D, encoders["ami_A"])
    await _check_fm(dut, h2, D, encoders["fm_A"])
    await _check_manchester(dut, h2, h1, D, encoders["man_A"])
    await _check_clock_mux(dut)

    dut._log.info("All encoder behaviour checks passed")
