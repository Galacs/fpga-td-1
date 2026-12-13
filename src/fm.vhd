library ieee;
use ieee.std_logic_1164.all;

entity fm is port (
		data, h2, rst 	: in std_logic;
		a1, a0			: out std_logic);
end fm;
	
architecture arch of fm is 
		signal s_a1, s_a0 : std_logic := '1';
		signal c_prev 		: std_logic := '0';
		signal s_data 		: std_logic := '0';
		-- c_prev = '0' -> première demi-période / c_prev = '1' -> seconde demi-période
begin
	
	process(h2, rst)
	begin
	
		if (rst = '1') then 
			s_a1 		<= '1';
			s_a0 		<= '1';
			c_prev 	<= '0';
			s_data 	<= '0';
		
		elsif (rising_edge(h2)) then
			
			if (c_prev = '0') then
			
				s_a0 <= not(s_a0);
				c_prev <= not(c_prev);
				s_data <= data;
			
			elsif (c_prev = '1') then
			
				if (s_data = '0') then
					
					s_a0 <= not(s_a0);
				
				end if;
			
			c_prev <= not(c_prev);
		
			end if;	
		
		end if;
		
   end process;
	
	a1 <= s_a1;
	a0 <= s_a0;

end arch;