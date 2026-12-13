library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mux is
    generic (
      in_w: integer := 2;
      in_n: integer := 5;
      sel_w: integer :=3
    );
    Port (
           ins    : IN    STD_LOGIC_vector(2*5-1 downto 0);
           sel    : IN    STD_LOGIC_vector(in_n - 1 downto 0);
           dehors    : out    STD_LOGIC_vector(in_w-1 downto 0));
end mux;

architecture Behavioral of mux is
  signal n: integer range 0 to 50;
begin
  n <= to_integer(unsigned(sel));
  dehors <= ins(n*in_w+in_w-1 downto n*in_w);
end Behavioral;

