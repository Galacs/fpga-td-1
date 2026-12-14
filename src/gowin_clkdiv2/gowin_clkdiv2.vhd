--Copyright (C)2014-2026 Gowin Semiconductor Corporation.
--All rights reserved.
--File Title: IP file
--Tool Version: V1.9.12.04
--IP Version: 1.0
--Part Number: GW5A-LV25MG121NC1/I0
--Device: GW5A-25
--Device Version: A
--Created Time: Mon Dec 14 08:33:27 2026

library IEEE;
use IEEE.std_logic_1164.all;

entity Gowin_CLKDIV2 is
    port (
        clkout: out std_logic;
        hclkin: in std_logic;
        resetn: in std_logic
    );
end Gowin_CLKDIV2;

architecture Behavioral of Gowin_CLKDIV2 is

    --component declaration
    component CLKDIV2
        port (
            CLKOUT: out std_logic;
            HCLKIN: in std_logic;
            RESETN: in std_logic
        );
    end component;

begin
    clkdiv2_inst: CLKDIV2
        port map (
            CLKOUT => clkout,
            HCLKIN => hclkin,
            RESETN => resetn
        );

end Behavioral; --Gowin_CLKDIV2
