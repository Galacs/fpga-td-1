library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity nrz is port (
    dehors  :   out std_logic_vector(1 downto 0);
    d       :   IN  STD_LOGIC);
end entity;

architecture Behavioral of nrz is
begin
    dehors <= d & '0';
end architecture;
