--Copyright (C)2014-2026 Gowin Semiconductor Corporation.
--All rights reserved.
--File Title: Template file for instantiation
--Tool Version: V1.9.12.04
--IP Version: 1.0
--Part Number: GW5A-LV25MG121NC1/I0
--Device: GW5A-25
--Device Version: A
--Created Time: Tue Dec 15 16:05:28 2026

--Change the instance name and port connections to the signal names
----------Copy here to design--------

component Gowin_DCS
    port (
        clkout: out std_logic;
        clksel: in std_logic_vector(3 downto 0);
        clkin0: in std_logic;
        clkin1: in std_logic;
        clkin2: in std_logic;
        clkin3: in std_logic
    );
end component;

your_instance_name: Gowin_DCS
    port map (
        clkout => clkout,
        clksel => clksel,
        clkin0 => clkin0,
        clkin1 => clkin1,
        clkin2 => clkin2,
        clkin3 => clkin3
    );

----------Copy end-------------------
