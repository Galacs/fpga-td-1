library ieee;
use ieee.std_logic_1164.all;

entity ami is port (
		data, h1, rst 	: in std_logic;
		a1, a0			: out std_logic);
end ami;
	
architecture arch of ami is 
		signal s_a1, s_a0, c_prev : std_logic := '0' ;
		-- c_prev = '0' -> le précédent était négatif / c_prev = '1' -> le précédent était positif
begin
	
	process(h1,rst)
	begin
	
		if (rst = '1') then 
			s_a1 <= '0';
			s_a0 <= '0';
			c_prev <= '0';
		
		elsif (rising_edge(h1)) then
			
			if  (data = '0')  then
				s_a1 <= '0';
				s_a0 <= '0';
			
			elsif (data = '1') then
			
				if (c_prev = '0') then
					s_a1 <= '1';
					s_a0 <= '0';
				
				elsif (c_prev = '1') then
					s_a1 <= '1';
					s_a0 <= '1';
					
				end if;
			
			c_prev <= not(c_prev);
			
			end if;
		
		end if;
		
   end process;
	
	a1 <= s_a1;
	a0 <= s_a0;

end arch;
