--Copyright (C)2014-2026 Gowin Semiconductor Corporation.
--All rights reserved.
--File Title: IP file
--Tool Version: V1.9.12.04
--IP Version: 1.0
--Part Number: GW5A-LV25MG121NC1/I0
--Device: GW5A-25
--Device Version: A
--Created Time: Tue Dec 15 16:05:28 2026

library IEEE;
use IEEE.std_logic_1164.all;

entity Gowin_DCS is
    port (
        clkout: out std_logic;
        clksel: in std_logic_vector(3 downto 0);
        clkin0: in std_logic;
        clkin1: in std_logic;
        clkin2: in std_logic;
        clkin3: in std_logic
    );
end Gowin_DCS;

architecture Behavioral of Gowin_DCS is

    signal gw_gnd: std_logic;

    --component declaration
    component DCS
        generic (
            DCS_MODE : STRING := "RISING"
        );
        port (
            CLKOUT: out std_logic;
            CLKSEL: in std_logic_vector(3 downto 0);
            CLKIN0: in std_logic;
            CLKIN1: in std_logic;
            CLKIN2: in std_logic;
            CLKIN3: in std_logic;
            SELFORCE: in std_logic
        );
    end component;

begin
    gw_gnd <= '0';

    dcs_inst: DCS
        generic map (
            DCS_MODE => "RISING"
        )
        port map (
            CLKOUT => clkout,
            CLKSEL => clksel,
            CLKIN0 => clkin0,
            CLKIN1 => clkin1,
            CLKIN2 => clkin2,
            CLKIN3 => clkin3,
            SELFORCE => gw_gnd
        );

end Behavioral; --Gowin_DCS
