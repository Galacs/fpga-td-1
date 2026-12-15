--Copyright (C)2014-2026 Gowin Semiconductor Corporation.
--All rights reserved.
--File Title: Template file for instantiation
--Part Number: GW5A-LV25MG121NC1/I0
--Device: GW5A-25
--Device Version: A


--Change the instance name and port connections to the signal names
----------Copy here to design--------
component Gowin_PLL
    port (
        clkin: in std_logic;
        clkout0: out std_logic;
        clkout1: out std_logic;
        clkout2: out std_logic;
        clkout3: out std_logic;
        mdclk: in std_logic
    );
end component;


your_instance_name: Gowin_PLL
    port map (
        clkin => clkin,
        clkout0 => clkout0,
        clkout1 => clkout1,
        clkout2 => clkout2,
        clkout3 => clkout3,
        mdclk => mdclk
    );


----------Copy end-------------------
