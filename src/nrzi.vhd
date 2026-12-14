library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity nrzi is
    Port (
           h1     : IN    STD_LOGIC;
          dehors  : out std_logic_vector(1 downto 0);
           d      : IN    STD_LOGIC);
end nrzi;

architecture Behavioral of nrzi is
  signal dehors_i: std_logic := '0';
begin
  process(h1)
  begin
    if falling_edge(h1) then
        if (d = '0') then
            dehors_i <= not dehors_i;
        end if;
    end if;
  end process;
dehors <= dehors_i & '0';
end Behavioral;

