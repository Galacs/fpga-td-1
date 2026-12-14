library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generator is port (
  R, H1 : in std_logic;
  D : out std_logic
  );
end generator;

architecture gen of generator is 
  signal code : std_logic_vector(38 downto 0) := "100110100101011110110001010111100100001";
  signal codeOut : std_logic := '0';
begin 
  process(H1, R)
  begin 
    if rising_edge(H1) then
        if (R='1') then
            code <= "100110100101011110110001010111100100001";
            codeOut <= '0';
        else 
          code <= (code(0) xor code(4)) & code(38 downto 1);
          codeOut <= code(0);
        end if; 
    end if;
  end process;

  D <= codeOut;
end gen;
