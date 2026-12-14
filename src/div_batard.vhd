library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity div_batard is port (
    clk_batard  :   out std_logic;
    clk       :   IN  STD_LOGIC);
end entity;

architecture Behavioral of div_batard is
    signal a:   integer range 0 to 50000000;
    signal clk_i: std_logic := '0';
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if a = 50000000/10 then
                a <= 0;
                clk_i <= not clk_i;
            else
                a <= a + 1;
            end if;
        end if;
    end process;
    clk_batard <= clk_i;
end architecture;
