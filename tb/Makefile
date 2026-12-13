SIM = ghdl
TOPLEVEL_LANG = vhdl

# RTL lives next to tb/ in src/
VHDL_SOURCES = $(CURDIR)/../src/nrz.vhd

# DUT entity and the Python module containing the tests
COCOTB_TOPLEVEL = nrz
COCOTB_TEST_MODULES = nrz_tb

# GHW waveform inside sim_build/
SIM_ARGS += --wave=$(SIM_BUILD)/nrz.fst

include $(shell cocotb-config --makefiles)/Makefile.sim
