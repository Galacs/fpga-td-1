library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generator is port (
  R, H1 : in std_logic;
  D : out std_logic
  );
end generator;

architecture gen of generator is 
  signal code : std_logic_vector(38 downto 0) := "100010011000100110001001100010010000000";
  signal codeOut : std_logic;
  signal codeIndice : integer range 0 to 38 :=0; 
begin 
  process(H1, R)
  begin 
    if rising_edge(H1) then
        if (R='1') then
            code <= (0 => '1', others => '0');
            codeIndice <= 0;
        else 
          if (codeIndice = 38) then
            codeIndice <=0;
            code <= (code(0) xor code(4)) & code(38 downto 1);
          else
            codeIndice <= codeIndice + 1; 
          end if;
          codeOut <= code(codeIndice);
        end if; 
    end if;
  end process;

  D <= codeOut;
end gen;
