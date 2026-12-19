-- tb_Main_module_bonus.vhd: testbench for the BONUS program (PROG = 1)
-- lwr, blt, ble, bgt, bge, jalr, jm, jalm.
-- Check the waveform: every bonus instruction ends with a store.
-- When memwrite = 1, dataadr and Writedata must show, in this order:
--   dataadr = C8  Writedata = 1     all the branches went the right way
--   dataadr = 00  Writedata = 5     (setup)
--   dataadr = 04  Writedata = 3     (setup)
--   dataadr = CC  Writedata = 3     lwr  loaded mem[4] = 3
--   dataadr = D0  Writedata = 80    jalr saved PC+4
--   dataadr = 10  Writedata = 9C    (setup)
--   dataadr = D4  Writedata = 1     jm worked
--   dataadr = 18  Writedata = B4    (setup)
--   dataadr = D8  Writedata = B0    jalm saved PC+4
--   dataadr = DC  Writedata = 55    the program reached its end
-- dataadr = FC (error flag) must never appear.
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Main_module_bonus is
end tb_Main_module_bonus;

architecture behavior of tb_Main_module_bonus is
  signal CLK, RST  : STD_LOGIC := '0';
  signal Writedata : STD_LOGIC_VECTOR(31 downto 0);
  signal dataadr   : STD_LOGIC_VECTOR(31 downto 0);
  signal memwrite  : STD_LOGIC;

  constant clk_period : time := 100 ns;
begin
  uut: entity work.Main_module
       generic map (PROG => 1)
       port map (CLK => CLK, RST => RST, Writedata => Writedata,
                 dataadr => dataadr, memwrite => memwrite);

  clk_process: process
  begin
    for i in 1 to 80 loop
      CLK <= '0'; wait for clk_period/2;
      CLK <= '1'; wait for clk_period/2;
    end loop;
    wait;
  end process;

  stim_proc: process
  begin
    RST <= '1';
    wait for 75 ns;
    RST <= '0';
    wait;
  end process;
end behavior;
