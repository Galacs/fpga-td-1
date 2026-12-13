library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity nrz is
    Port (
      dehors  : out std_logic_vector(1 downto 0);
      d      : IN    STD_LOGIC);
end nrz;

architecture Behavioral of nrz is
  signal dehors_i: std_logic := 'U';
begin
  process(D)
  begin
    if (dehors_i = 'U') then
      dehors_i <= d;
    else
      dehors_i <= not dehors_i;
    end if;
  end process;
dehors <= dehors_i & '0';
end Behavioral;
