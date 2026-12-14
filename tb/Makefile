SIM = ghdl
TOPLEVEL_LANG = vhdl

# DUT defaults to nrz; override with `make DUT=nrzi`.
DUT ?= nrz

# RTL lives next to tb/ in src/
VHDL_SOURCES = $(CURDIR)/../src/$(DUT).vhd

# DUT entity and the Python module containing the tests
COCOTB_TOPLEVEL = $(DUT)
COCOTB_TEST_MODULES = $(DUT)_tb

# Waveform inside sim_build/
SIM_ARGS += --wave=$(SIM_BUILD)/$(DUT).fst

include $(shell cocotb-config --makefiles)/Makefile.sim
