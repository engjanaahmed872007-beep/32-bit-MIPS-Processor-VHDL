-- tb_instr_memory.vhd: testbench for the instruction memory (check the waveform)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_instr_memory is
end tb_instr_memory;

architecture behavior of tb_instr_memory is
  signal addr   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal instr0 : STD_LOGIC_VECTOR(31 downto 0);   -- PROG = 0 (project program)
  signal instr1 : STD_LOGIC_VECTOR(31 downto 0);   -- PROG = 1 (bonus program)
begin
  uut0: entity work.instr_memory generic map (PROG => 0) port map (addr => addr, instr => instr0);
  uut1: entity work.instr_memory generic map (PROG => 1) port map (addr => addr, instr => instr1);

  stim_proc: process
  begin
    addr <= x"00000000"; wait for 100 ns;   -- instr0 = 20020005 (addi), instr1 = 20010003 (addi)
    addr <= x"00000018"; wait for 100 ns;   -- instr0 = 10A7000A (beq)
    addr <= x"0000003C"; wait for 100 ns;   -- instr0 = 08000011 (j)
    addr <= x"00000044"; wait for 100 ns;   -- instr0 = AC020054 (sw), last instruction
    addr <= x"00000070"; wait for 100 ns;   -- instr1 = 616C2000 (lwr)
    addr <= x"000000F0"; wait for 100 ns;   -- unused word: instr0 = 00000000
    wait;
  end process;
end behavior;