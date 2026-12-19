
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Mux2 is
end tb_Mux2;

architecture behavior of tb_Mux2 is
  signal I0, I1 : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal S      : STD_LOGIC := '0';
  signal y      : STD_LOGIC_VECTOR(31 downto 0);
begin
  uut: entity work.Mux2
       generic map (n => 32)
       port map (I0 => I0, I1 => I1, S => S, y => y);

  stim_proc: process
  begin
    I0 <= x"00000001"; I1 <= x"00000002";
    S <= '0'; wait for 100 ns;   
    S <= '1'; wait for 100 ns;  

    I0 <= x"AAAAAAAA"; I1 <= x"55555555";
    S <= '0'; wait for 100 ns;   
    S <= '1'; wait for 100 ns;  

    I0 <= x"FFFFFFFF"; I1 <= x"00000000";
    S <= '0'; wait for 100 ns; 
    S <= '1'; wait for 100 ns;   
    wait;
  end process;
end behavior;
