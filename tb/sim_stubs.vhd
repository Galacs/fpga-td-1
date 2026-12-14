-- Simulation-only models for the top-level testbench.
--
-- * div_batard in src/ divides the board clock by ~10,000,002.  The real
--   divider would make a top-level simulation take far too long, so this
--   replacement divides by 2 instead.  The h1/h2 ratio is unchanged because
--   Gowin_CLKDIV22 below still divides h2 by 2 to produce h1.
-- * CLKDIV is a Gowin primitive.  This behavioural model implements the
--   divide-by-2 mode used by Gowin_CLKDIV22 so no vendor library is needed.

library ieee;
use ieee.std_logic_1164.all;

entity div_batard is
    port (
        clk_batard : out std_logic;
        clk        : in std_logic
    );
end entity;

architecture sim of div_batard is
    signal clk_i : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            clk_i <= not clk_i;
        end if;
    end process;
    clk_batard <= clk_i;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity CLKDIV is
    generic (
        DIV_MODE : string := "2"
    );
    port (
        CLKOUT : out std_logic;
        HCLKIN : in std_logic;
        RESETN : in std_logic;
        CALIB  : in std_logic
    );
end entity;

architecture sim of CLKDIV is
    signal q : std_logic := '0';
begin
    process(HCLKIN, RESETN)
    begin
        if RESETN = '0' then
            q <= '0';
        elsif rising_edge(HCLKIN) then
            q <= not q;
        end if;
    end process;
    CLKOUT <= q;
end architecture;
