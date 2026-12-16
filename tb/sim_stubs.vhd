-- Simulation-only models for the top-level testbench.
--
-- The real Gowin_PLL, Gowin_DCS and Gowin_CLKDIV are vendor primitives/IP.
-- For functional simulation these simple models are used:
--
-- * Gowin_PLL provides free-running clocks at scaled frequencies that keep
--   the real 1:2:4:8 ratio: 12.5 / 25 / 50 / 100 MHz instead of
--   100 / 200 / 400 / 800 MHz, so the simulation stays fast.
-- * div_batard is scaled to match: clk_1hz toggles every 8 input clocks and
--   clk_4hz every 2 input clocks (same 4:1 frequency ratio as the real
--   divider, but much faster).
-- * Gowin_DCS is a simple one-hot clock mux.
-- * CLKDIV is the divide-by-2 primitive used by Gowin_CLKDIV22.

library ieee;
use ieee.std_logic_1164.all;

entity div_batard is
    generic (
        CLK_FREQ_HZ : integer := 100000000
    );
    port (
        clk_1hz : out std_logic;
        clk_4hz : out std_logic;
        clk     : in  std_logic
    );
end entity;

architecture sim of div_batard is
    signal clk_1hz_i : std_logic := '0';
    signal clk_4hz_i : std_logic := '0';
    signal cnt_1hz   : integer range 0 to 7 := 0;
    signal cnt_4hz   : integer range 0 to 1 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if cnt_1hz = 7 then
                cnt_1hz   <= 0;
                clk_1hz_i <= not clk_1hz_i;
            else
                cnt_1hz <= cnt_1hz + 1;
            end if;

            if cnt_4hz = 1 then
                cnt_4hz   <= 0;
                clk_4hz_i <= not clk_4hz_i;
            else
                cnt_4hz <= cnt_4hz + 1;
            end if;
        end if;
    end process;

    clk_1hz <= clk_1hz_i;
    clk_4hz <= clk_4hz_i;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity Gowin_PLL is
    port (
        clkin: in std_logic;
        clkout0: out std_logic;
        clkout1: out std_logic;
        clkout2: out std_logic;
        clkout3: out std_logic;
        mdclk: in std_logic
    );
end entity;

architecture sim of Gowin_PLL is
    signal clkout0_i : std_logic := '0';
    signal clkout1_i : std_logic := '0';
    signal clkout2_i : std_logic := '0';
    signal clkout3_i : std_logic := '0';
begin
    process begin wait for 40 ns; clkout0_i <= not clkout0_i; end process;
    process begin wait for 20 ns; clkout1_i <= not clkout1_i; end process;
    process begin wait for 10 ns; clkout2_i <= not clkout2_i; end process;
    process begin wait for 5 ns;  clkout3_i <= not clkout3_i; end process;

    clkout0 <= clkout0_i;
    clkout1 <= clkout1_i;
    clkout2 <= clkout2_i;
    clkout3 <= clkout3_i;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity Gowin_DCS is
    port (
        clkout: out std_logic;
        clksel: in std_logic_vector(3 downto 0);
        clkin0: in std_logic;
        clkin1: in std_logic;
        clkin2: in std_logic;
        clkin3: in std_logic
    );
end entity;

architecture sim of Gowin_DCS is
begin
    process(clksel, clkin0, clkin1, clkin2, clkin3)
    begin
        case clksel is
            when "0001" => clkout <= clkin0;
            when "0010" => clkout <= clkin1;
            when "0100" => clkout <= clkin2;
            when "1000" => clkout <= clkin3;
            when others => clkout <= clkin0;
        end case;
    end process;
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
