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
           ins : in std_logic_vector(in_w*in_n - 1 downto 0);
           sel      : IN    STD_LOGIC_vector(sel_w - 1 downto 0);
           dehors   : out   STD_LOGIC_vector(in_w-1 downto 0));
end mux;

architecture Behavioral of mux is
  signal n: integer range 0 to 50;
begin
  n <= to_integer(unsigned(sel));
  --dehors <= ins(n*in_w+in_w-1 downto n*in_w);
  dehors <= ins(in_w*in_n - 1 - n*in_w downto in_w*in_n - in_w - n*in_w);
end Behavioral;

