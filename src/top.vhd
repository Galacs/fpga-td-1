library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top is port (
    leds  :   out std_logic_vector(1 downto 0);
    sels   :   in std_logic_vector(2 downto 0);
    sel_leds  :   out std_logic_vector(2 downto 0);
    rst  :   in STD_LOGIC;
    h2_clk_led  :   OUt std_logic;
    h1_clk_led  :   OUt std_logic;
    d_led  :   OUt std_logic;
    outs_p: out std_logic_vector(4 downto 0);
    gnds    :   out std_logic_vector(3 downto 0);
    nclk_mux_sel    :   in std_logic_vector(3 downto 0);
    clk  :   IN  STD_LOGIC);
end entity;

architecture Behavioral of top is
    component mux
        generic (
          in_w: integer;
          in_n: integer;
          sel_w: integer
        );
        Port (
               ins : in std_logic_vector(in_w*in_n - 1 downto 0);
               sel      : IN    STD_LOGIC_vector(sel_w - 1 downto 0);
               dehors   : out   STD_LOGIC_vector(in_w-1 downto 0)
        );
    end component;
    component Gowin_CLKDIV22
        port (
            clkout: out std_logic;
            hclkin: in std_logic;
            resetn: in std_logic
        );
    end component;
    component div_batard
        port (
        clk_batard  :   out std_logic;
        clk       :   IN  STD_LOGIC);
    end component;
    component generator
        port (
          R, H1 : in std_logic;
          D : out std_logic
          );
    end component;
    component nrz
        port (
        dehors  :   out std_logic_vector(1 downto 0);
        d       :   IN  STD_LOGIC);
    end component;
    component man
	port (
		d, h1, h2 : in std_logic;
		A0m, A1m  : out std_logic
	);
    end component;
    component nrzi
        port (
            h1     : in std_logic;
            dehors : out std_logic_vector(1 downto 0);
            d      : in std_logic
        );
    end component;
    component ami
        port (
            data, h1, rst : in std_logic;
            a1, a0        : out std_logic
        );
    end component;
    component fm
        port (
            data, h2, rst : in std_logic;
            a1, a0        : out std_logic
        );
    end component;
    signal leds_i  :  std_logic_vector(1 downto 0);
    signal clk_i    :   std_logic;
    signal clk_ii    :   std_logic;
    signal D    :   std_logic;
    signal nrz_A:   std_logic_vector(1 downto 0);
    signal man_A:   std_logic_vector(1 downto 0);
    signal nrzi_A:  std_logic_vector(1 downto 0);
    signal ami_A:   std_logic_vector(1 downto 0);
    signal fm_A:    std_logic_vector(1 downto 0);
begin
  mux_1 : mux
    generic map (
      in_w => 2,
      in_n => 5,
      sel_w => 3
    )
    port map (
      sel => sels,
      ins => nrz_A & nrzi_A & ami_A & fm_A & man_A,
      dehors => leds_i
    );

  div_batard_1 : div_batard
    port map (
      clk => clk,
      clk_batard => clk_i
    );
  nrz_1 : nrz
    port map (
      d => D,
      dehors => nrz_A
    );
  man_1 : man
    port map (
      d => D,
      h1 => clk_ii,
      h2 => clk_i,
      a0m => man_A(0),
      a1m => man_A(1)
    );
  nrzi_1 : nrzi
    port map (
      h1 => clk_ii,
      d => D,
      dehors => nrzi_A
    );
  ami_1 : ami
    port map (
      data => D,
      h1 => clk_ii,
      rst => not rst,
      a1 => ami_A(1),
      a0 => ami_A(0)
    );
  fm_1 : fm
    port map (
      data => D,
      h2 => clk_i,
      rst => not rst,
      a1 => fm_A(1),
      a0 => fm_A(0)
    );

    div_2: Gowin_CLKDIV22
    port map (
        clkout => clk_ii,
        hclkin => clk_i,
        resetn => '1'
    );

    gen_v: generator
    port map (
        H1 => clk_ii,
        R => '0',
        D => D
    );

    leds <= not leds_i;
    sel_leds <= not sels;
    h2_clk_led <= clk_i;
    h1_clk_led <= clk_ii;
    d_led <= not D;
    outs_p <= clk_i & clk_ii & D & leds_i;
    gnds <= (others => '0');
end architecture;


--library IEEE;
--use IEEE.STD_LOGIC_1164.ALL;
--use IEEE.NUMERIC_STD.ALL;

--entity top is port (
--    led  :   out STD_LOGIC;
--    rst  :   in STD_LOGIC;
--    clk  :   IN  STD_LOGIC);
--end entity;

--architecture Behavioral of top is
--    component Gowin_CLKDIV
--        port (
--            clkout: out std_logic;
--            hclkin: in std_logic;
--            resetn: in std_logic
--        );
--end component;
--    signal a: integer range 0 to (50000000/8)/8 := 0;
--    signal led_i: std_logic := '0';
--    signal clk_i: std_logic;
--    signal clk_ii: std_logic;
--begin

--    div: Gowin_CLKDIV
--        port map (
--            clkout => clk_i,
--            hclkin => clk,
--            resetn => rst
--        );
--    divv: Gowin_CLKDIV
--        port map (
--            clkout => clk_ii,
--            hclkin => clk_i,
--            resetn => rst
--        );

--    process (clk_ii)
--    begin
--        if rising_edge(clk_ii) then
--            if a = (50000000/8)/8 then
--                a <= 0;
--                led_i <= not led_i;
--            else
--                a <= a + 1;
--            end if;
--        end if;
--    end process;
--    led <= led_i;
--end architecture;
