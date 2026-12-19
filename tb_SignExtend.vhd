-- tb_SignExtend.vhd: testbench for the 16-bit to 32-bit sign extension (check the waveform)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_SignExtend is
end tb_SignExtend;

architecture behavior of tb_SignExtend is
  signal a : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
  signal y : STD_LOGIC_VECTOR(31 downto 0);
begin
  uut: entity work.SignExtend
       port map (a => a, y => y);

  stim_proc: process
  begin
    a <= x"0005"; wait for 100 ns;   -- y = 00000005
    a <= x"7FFF"; wait for 100 ns;   -- y = 00007FFF  (largest positive)
    a <= x"8000"; wait for 100 ns;   -- y = FFFF8000  (most negative)
    a <= x"FFFB"; wait for 100 ns;   -- y = FFFFFFFB  (-5)
    a <= x"FFFF"; wait for 100 ns;   -- y = FFFFFFFF  (-1)
    a <= x"0000"; wait for 100 ns;   -- y = 00000000
    wait;
  end process;
end behavior;
