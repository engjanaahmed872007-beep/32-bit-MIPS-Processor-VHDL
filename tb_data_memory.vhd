-- tb_data_memory.vhd: testbench for the data memory (check the waveform)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_data_memory is
end tb_data_memory;

architecture behavior of tb_data_memory is
  signal clk        : STD_LOGIC := '0';
  signal MemWrite   : STD_LOGIC := '0';
  signal MemRead    : STD_LOGIC := '0';
  signal address    : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal write_data : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
  signal read_data  : STD_LOGIC_VECTOR(31 downto 0);

  constant clk_period : time := 100 ns;
begin
  uut: entity work.data_memory
       port map (clk => clk, MemWrite => MemWrite, MemRead => MemRead,
                 address => address, write_data => write_data, read_data => read_data);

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
    -- sw: write 7 at address 0x50 and 11 at address 0x54 (on the rising edges)
    MemWrite <= '1';
    address <= x"00000050"; write_data <= x"00000007"; wait for clk_period;
    address <= x"00000054"; write_data <= x"0000000B"; wait for clk_period;
    MemWrite <= '0';
    -- lw: read them back
    MemRead <= '1';
    address <= x"00000050"; wait for clk_period;   -- read_data = 00000007
    address <= x"00000054"; wait for clk_period;   -- read_data = 0000000B
    MemRead <= '0';                                -- read_data = 00000000 (MemRead = 0)
    wait for clk_period;
    -- without MemWrite nothing is written
    address <= x"00000050"; write_data <= x"000000AA"; wait for clk_period;
    MemRead <= '1'; wait for clk_period;           -- read_data is still 00000007
    wait;
  end process;
end behavior;
