-- tb_adder.vhd: testbench for the 32-bit adder (check the waveform)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_adder is
end tb_adder;

architecture behavior of tb_adder is
  signal a, b : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal y    : STD_LOGIC_VECTOR(31 downto 0);
begin
  uut: entity work.adder
       port map (a => a, b => b, y => y);

  stim_proc: process
  begin
    a <= x"00000010"; b <= x"00000004"; wait for 100 ns;   -- y = 00000014 (PC + 4)
    a <= x"00000014"; b <= x"00000008"; wait for 100 ns;   -- y = 0000001C
    a <= x"00000000"; b <= x"00000000"; wait for 100 ns;   -- y = 00000000
    a <= x"FFFFFFFF"; b <= x"00000001"; wait for 100 ns;   -- y = 00000000 (carry is lost)
    wait;
  end process;
end behavior;
