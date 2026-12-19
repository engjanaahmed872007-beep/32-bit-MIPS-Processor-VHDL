-- tb_Main_module.vhd: testbench for the whole processor, project test program
-- (add, sub, and, or, slt, addi, lw, sw, beq, j).
-- Check the waveform: if successful, the CPU writes the value 7 to address 84,
-- that is memwrite = 1 with dataadr = 00000054 and Writedata = 00000007.
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Main_module is
end tb_Main_module;

architecture behavior of tb_Main_module is
  signal CLK, RST  : STD_LOGIC := '0';
  signal Writedata : STD_LOGIC_VECTOR(31 downto 0);
  signal dataadr   : STD_LOGIC_VECTOR(31 downto 0);
  signal memwrite  : STD_LOGIC;

  constant clk_period : time := 100 ns;
begin
  uut: entity work.Main_module
       generic map (PROG => 0)
       port map (CLK => CLK, RST => RST, Writedata => Writedata,
                 dataadr => dataadr, memwrite => memwrite);

  clk_process: process
  begin
    for i in 1 to 40 loop             -- 40 clock cycles are enough for the program
      CLK <= '0'; wait for clk_period/2;
      CLK <= '1'; wait for clk_period/2;
    end loop;
    wait;
  end process;

  stim_proc: process
  begin
    RST <= '1';                       -- reset: PC = 0
    wait for 75 ns;
    RST <= '0';                       -- the program starts
    wait;
  end process;
end behavior;
