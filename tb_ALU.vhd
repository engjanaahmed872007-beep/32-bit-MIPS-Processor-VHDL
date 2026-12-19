-- tb_ALU.vhd: testbench for the ALU (check the waveform, show dataout in hex)
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ALU is
end tb_ALU;

architecture behavior of tb_ALU is
  signal data1, data2 : STD_LOGIC_VECTOR(31 downto 0) := (others => '0'); --3ala4an mayeb2a4 fe ay unknown values
  signal aluop        : STD_LOGIC_VECTOR(3 downto 0)  := (others => '0');
  signal dataout      : STD_LOGIC_VECTOR(31 downto 0);
  signal zflag        : STD_LOGIC;
begin
  uut: entity work.ALU
       port map (data1 => data1, data2 => data2, aluop => aluop,
                 dataout => dataout, zflag => zflag);

  stim_proc: process
  begin
    data1 <= x"F0F0F0F0"; data2 <= x"FF00FF00";
    aluop <= "0000"; wait for 100 ns;   -- AND = F000F000
    aluop <= "0001"; wait for 100 ns;   -- OR  = FFF0FFF0
    aluop <= "1100"; wait for 100 ns;   -- NOR = 000F000F

    data1 <= x"00000005"; data2 <= x"00000007";
    aluop <= "0010"; wait for 100 ns;   -- ADD = 0000000C
    aluop <= "0110"; wait for 100 ns;   -- SUB = FFFFFFFE (5 - 7 = -2)
    aluop <= "0111"; wait for 100 ns;   -- SLT = 00000001 (5 < 7)

    data1 <= x"0000000A"; data2 <= x"00000003";
    aluop <= "0110"; wait for 100 ns;   -- SUB = 00000007
    aluop <= "0111"; wait for 100 ns;   -- SLT = 00000000 (10 >= 3), zflag = 1

    data1 <= x"FFFFFFFF"; data2 <= x"00000001";
    aluop <= "0010"; wait for 100 ns;   -- ADD = 00000000 (carry lost), zflag = 1
    aluop <= "0111"; wait for 100 ns;   -- SLT = 00000001 (-1 < 1, signed)

    data1 <= x"00000009"; data2 <= x"00000009";
    aluop <= "0110"; wait for 100 ns;   -- SUB = 00000000, zflag = 1
    aluop <= "0111"; wait for 100 ns;   -- SLT = 00000000 (equal), zflag = 1

    data1 <= x"F0F0F0F0"; data2 <= x"0F0F0F0F";
    aluop <= "0000"; wait for 100 ns;   -- AND = 00000000, zflag = 1
    aluop <= "1111"; wait for 100 ns;   -- unused code = 00000000

    aluop <= "0000"; data1 <= x"00000000"; data2 <= x"00000000"; wait for 100 ns;
    wait;
  end process;
end behavior;
