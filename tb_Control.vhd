-- tb_Control.vhd: testbench for the main Control unit (check the waveform)
-- After each line, the comment lists the outputs that must be 1.
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Control is
end tb_Control;

architecture behavior of tb_Control is
  signal Opcode : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
  signal RegDst, Jump, Branch, MemRead, MemtoReg : STD_LOGIC;
  signal MemWrite, ALUSrc, RegWrite              : STD_LOGIC;
  signal ALUOp   : STD_LOGIC_VECTOR(1 downto 0);
  signal BrType  : STD_LOGIC_VECTOR(2 downto 0);
  signal JumpReg, JumpMem, Link : STD_LOGIC;
begin
  uut: entity work.Control
       port map (Opcode => Opcode, RegDst => RegDst, Jump => Jump, Branch => Branch,
                 MemRead => MemRead, MemtoReg => MemtoReg, ALUOp => ALUOp,
                 MemWrite => MemWrite, ALUSrc => ALUSrc, RegWrite => RegWrite,
                 BrType => BrType, JumpReg => JumpReg, JumpMem => JumpMem, Link => Link);

  stim_proc: process
  begin
    Opcode <= "000000"; wait for 100 ns;   -- R-type: RegDst, ALUOp=10, RegWrite
    Opcode <= "100011"; wait for 100 ns;   -- lw: MemRead, MemtoReg, ALUSrc, RegWrite
    Opcode <= "101011"; wait for 100 ns;   -- sw: MemWrite, ALUSrc
    Opcode <= "000100"; wait for 100 ns;   -- beq: Branch, ALUOp=01, BrType=001
    Opcode <= "000010"; wait for 100 ns;   -- j: Jump
    Opcode <= "001000"; wait for 100 ns;   -- addi: ALUSrc, RegWrite
    Opcode <= "011000"; wait for 100 ns;   -- lwr: RegDst, MemRead, MemtoReg, RegWrite
    Opcode <= "010100"; wait for 100 ns;   -- blt: Branch, ALUOp=01, BrType=010
    Opcode <= "010101"; wait for 100 ns;   -- ble: Branch, ALUOp=01, BrType=011
    Opcode <= "010110"; wait for 100 ns;   -- bgt: Branch, ALUOp=01, BrType=100
    Opcode <= "010111"; wait for 100 ns;   -- bge: Branch, ALUOp=01, BrType=101
    Opcode <= "011001"; wait for 100 ns;   -- jalr: RegDst, RegWrite, JumpReg, Link
    Opcode <= "011010"; wait for 100 ns;   -- jm: MemRead, ALUSrc, JumpMem
    Opcode <= "011011"; wait for 100 ns;   -- jalm: MemRead, ALUSrc, RegWrite, JumpMem, Link
    Opcode <= "111111"; wait for 100 ns;   -- unused: all off
    wait;
  end process;
end behavior;
