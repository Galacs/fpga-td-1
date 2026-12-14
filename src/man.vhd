library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity man is
	port (
		d, h1, h2 : in std_logic;
		A0m, A1m  : out std_logic
	);
end man;

architecture ma of man is
	signal A0i, A1i : std_logic;
begin
	process(h1, h2)
	begin
		if rising_edge(h2) then
			if h1 = '1' then
				if (d = '0') then
					A0i <= '0';
					A1i <= '1';
				elsif (d = '1') then
					A0i <= '1';
					A1i <= '1';
				end if;
				
			elsif h1 = '0' then
				if (d = '0') then
					A0i <= '1';
					A1i <= '1';
				elsif (d = '1') then
					A0i <= '0';
					A1i <= '1';
				end if;
			end if;
		end if;
	end process;

	A0m <= A0i;
	A1m <= A1i;
end ma;
