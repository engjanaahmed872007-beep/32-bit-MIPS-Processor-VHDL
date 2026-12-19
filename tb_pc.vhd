-- tb_pc.vhd: testbench for the PC register (check the waveform)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_pc is
end tb_pc;

architecture behavior of tb_pc is
  signal clk    : STD_LOGIC := '0';
  signal reset  : STD_LOGIC := '1';
  signal pc_in  : STD_LOGIC_VECTOR(31 downto 0) := x"00000004";
  signal pc_out : STD_LOGIC_VECTOR(31 downto 0);

  constant clk_period : time := 100 ns;
begin
  uut: entity work.PC
       port map (clk => clk, reset => reset, pc_in => pc_in, pc_out => pc_out);

  clk_process: process
  begin
    for i in 1 to 8 loop
      clk <= '0'; wait for clk_period/2;
      clk <= '1'; wait for clk_period/2;
    end loop;
    wait;
  end process;

  stim_proc: process
  begin
    reset <= '1'; wait for 120 ns;              -- pc_out = 0 (reset)
    reset <= '0'; wait for 100 ns;              -- next rising edge: pc_out = 4
    pc_in <= x"00000008"; wait for 100 ns;      -- next rising edge: pc_out = 8
    pc_in <= x"0000000C"; wait for 100 ns;      -- next rising edge: pc_out = C
    reset <= '1'; wait for 100 ns;              -- pc_out = 0 at once (asynchronous reset)
    wait;
  end process;
end behavior;
