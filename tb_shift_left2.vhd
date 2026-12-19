-- tb_shift_left2.vhd: testbench for both shift-left-2 blocks (check the waveform)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_shift_left2 is
end tb_shift_left2;

architecture behavior of tb_shift_left2 is
  signal b_in  : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal b_out : STD_LOGIC_VECTOR(31 downto 0);
  signal j_in  : STD_LOGIC_VECTOR(25 downto 0) := (others => '0');
  signal j_out : STD_LOGIC_VECTOR(27 downto 0);
begin
  uut1: entity work.Shift_Left2    port map (data_in => b_in, data_out => b_out);
  uut2: entity work.ShiftLeft2Jump port map (data_in => j_in, data_out => j_out);

  stim_proc: process
  begin
    b_in <= x"00000001"; j_in <= "00" & x"000011"; wait for 100 ns;   -- b_out = 00000004, j_out = 0000044
    b_in <= x"FFFFFFFF";                           wait for 100 ns;   -- b_out = FFFFFFFC
    b_in <= x"0000000A";                           wait for 100 ns;   -- b_out = 00000028
    wait;
  end process;
end behavior;
