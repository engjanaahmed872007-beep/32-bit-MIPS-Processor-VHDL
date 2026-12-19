-- tb_ALU_Control.vhd: testbench for the ALU control (check the waveform)
-- ALUOp = 00 (add) and 01 (sub) ignore funct; ALUOp = 10 decodes funct.
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ALU_Control is
end tb_ALU_Control;

architecture behavior of tb_ALU_Control is
  signal ALUOp        : STD_LOGIC_VECTOR(1 downto 0) := "00";
  signal Funct        : STD_LOGIC_VECTOR(5 downto 0) := "000000";
  signal ALUOperation : STD_LOGIC_VECTOR(3 downto 0);
begin
  uut: entity work.ALU_Control
       port map (ALUOp => ALUOp, Funct => Funct, ALUOperation => ALUOperation);

  stim_proc: process
  begin
    ALUOp <= "00"; Funct <= "101010"; wait for 100 ns;   -- lw/sw/addi ADD: ALUOperation = 0010
    ALUOp <= "00"; Funct <= "000000"; wait for 100 ns;   -- lw/sw/addi ADD, funct ignored: ALUOperation = 0010
    ALUOp <= "01"; Funct <= "100100"; wait for 100 ns;   -- beq SUB: ALUOperation = 0110
    ALUOp <= "01"; Funct <= "000000"; wait for 100 ns;   -- beq SUB, funct ignored: ALUOperation = 0110
    ALUOp <= "10"; Funct <= "100000"; wait for 100 ns;   -- R add: ALUOperation = 0010
    ALUOp <= "10"; Funct <= "100010"; wait for 100 ns;   -- R sub: ALUOperation = 0110
    ALUOp <= "10"; Funct <= "100100"; wait for 100 ns;   -- R and: ALUOperation = 0000
    ALUOp <= "10"; Funct <= "100101"; wait for 100 ns;   -- R or: ALUOperation = 0001
    ALUOp <= "10"; Funct <= "100111"; wait for 100 ns;   -- R nor: ALUOperation = 1100
    ALUOp <= "10"; Funct <= "101010"; wait for 100 ns;   -- R slt: ALUOperation = 0111
    ALUOp <= "10"; Funct <= "111111"; wait for 100 ns;   -- R unsupported funct: ALUOperation = 0000
    ALUOp <= "11"; Funct <= "100000"; wait for 100 ns;   -- ALUOp 11 unused: ALUOperation = 0000
    wait;
  end process;
end behavior;
