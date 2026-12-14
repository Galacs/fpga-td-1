SIM = ghdl
TOPLEVEL_LANG = vhdl

# DUT defaults to nrz; override with `make DUT=nrzi` or `make DUT=top`.
DUT ?= nrz

ifeq ($(DUT),top)
# The top-level needs all encoders.  div_batard is too slow for simulation
# and CLKDIV is a Gowin primitive, so sim_stubs.vhd provides fast
# simulation-only replacements for those two.
VHDL_SOURCES = \
    $(CURDIR)/sim_stubs.vhd \
    $(CURDIR)/../src/mux.vhd \
    $(CURDIR)/../src/nrz.vhd \
    $(CURDIR)/../src/nrzi.vhd \
    $(CURDIR)/../src/man.vhd \
    $(CURDIR)/../src/ami.vhd \
    $(CURDIR)/../src/fm.vhd \
    $(CURDIR)/../src/generator.vhd \
    $(CURDIR)/../src/gowin_clkdiv22/gowin_clkdiv22.vhd \
    $(CURDIR)/../src/top.vhd
COMPILE_ARGS += --std=08 -fsynopsys
else
# RTL lives next to tb/ in src/
VHDL_SOURCES = $(CURDIR)/../src/$(DUT).vhd
endif

# DUT entity and the Python module containing the tests
COCOTB_TOPLEVEL = $(DUT)
COCOTB_TEST_MODULES = $(DUT)_tb

# Waveform inside sim_build/
SIM_ARGS += --wave=$(SIM_BUILD)/$(DUT).fst

include $(shell cocotb-config --makefiles)/Makefile.sim
