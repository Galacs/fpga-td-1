library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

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

architecture Behavioral of div_batard is
    constant HALF_1HZ : integer := (CLK_FREQ_HZ / 2) - 1;
    constant HALF_4HZ : integer := (CLK_FREQ_HZ / 8) - 1;

    signal a_1hz : integer range 0 to HALF_1HZ := 0;
    signal a_4hz : integer range 0 to HALF_4HZ := 0;
    signal clk_1hz_i : std_logic := '0';
    signal clk_4hz_i : std_logic := '0';
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if a_1hz = HALF_1HZ then
                a_1hz <= 0;
                clk_1hz_i <= not clk_1hz_i;
            else
                a_1hz <= a_1hz + 1;
            end if;

            if a_4hz = HALF_4HZ then
                a_4hz <= 0;
                clk_4hz_i <= not clk_4hz_i;
            else
                a_4hz <= a_4hz + 1;
            end if;
        end if;
    end process;

    clk_1hz <= clk_1hz_i;
    clk_4hz <= clk_4hz_i;
end architecture;
