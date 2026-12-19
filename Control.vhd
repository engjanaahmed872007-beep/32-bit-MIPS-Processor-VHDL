
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Control is
    port (
        Opcode   : in  STD_LOGIC_VECTOR(5 downto 0);  -- Instruction[31-26]
        RegDst   : out STD_LOGIC;  -- 1: dest reg = rd (Instr[15-11]), 0: rt (Instr[20-16])
        Jump     : out STD_LOGIC;  -- 1: PC <= jump address
        Branch   : out STD_LOGIC;  -- 1: conditional branch (condition chosen by BrType)
        MemRead  : out STD_LOGIC;  -- 1: read data memory
        MemtoReg : out STD_LOGIC;  -- 1: write memory data to register, 0: ALU result
        ALUOp    : out STD_LOGIC_VECTOR(1 downto 0);  -- goes to ALU control
        MemWrite : out STD_LOGIC;  -- 1: write data memory (sw)
        ALUSrc   : out STD_LOGIC;  -- 1: ALU 2nd operand = sign-extended immediate
        RegWrite : out STD_LOGIC;  -- 1: write the register file
        -- bonus
        BrType   : out STD_LOGIC_VECTOR(2 downto 0);  -- 001 beq 010 blt 011 ble 100 bgt 101 bge
        JumpReg  : out STD_LOGIC;  -- 1: PC <= rs value
        JumpMem  : out STD_LOGIC;  -- 1: PC <= data-memory output
        Link     : out STD_LOGIC   -- 1: write PC+4 into the destination register
    );
end Control;

architecture Behavioral of Control is
    constant OP_RTYPE : STD_LOGIC_VECTOR(5 downto 0) := "000000";
    constant OP_LW    : STD_LOGIC_VECTOR(5 downto 0) := "100011";
    constant OP_SW    : STD_LOGIC_VECTOR(5 downto 0) := "101011";
    constant OP_BEQ   : STD_LOGIC_VECTOR(5 downto 0) := "000100";
    constant OP_J     : STD_LOGIC_VECTOR(5 downto 0) := "000010";
    constant OP_ADDI  : STD_LOGIC_VECTOR(5 downto 0) := "001000";
    -- bonus opcodes (unused slots of the MIPS opcode map; 0x18 is left free)
    constant OP_JALR  : STD_LOGIC_VECTOR(5 downto 0) := "011001";  -- 0x19
    constant OP_JM    : STD_LOGIC_VECTOR(5 downto 0) := "011010";  -- 0x1A
    constant OP_JALM  : STD_LOGIC_VECTOR(5 downto 0) := "011011";  -- 0x1B
    constant OP_BLT   : STD_LOGIC_VECTOR(5 downto 0) := "010100";  -- 0x14
    constant OP_BLE   : STD_LOGIC_VECTOR(5 downto 0) := "010101";  -- 0x15
    constant OP_BGT   : STD_LOGIC_VECTOR(5 downto 0) := "010110";  -- 0x16
    constant OP_BGE   : STD_LOGIC_VECTOR(5 downto 0) := "010111";  -- 0x17
begin

    process (Opcode)
    begin
        -- Default: everything off, so unknown opcodes do nothing harmful.
        RegDst   <= '0';  Jump    <= '0';  Branch   <= '0';  MemRead <= '0';
        MemtoReg <= '0';  ALUOp   <= "00"; MemWrite <= '0';  ALUSrc  <= '0';
        RegWrite <= '0';
        BrType   <= "000"; JumpReg <= '0'; JumpMem  <= '0';  Link    <= '0';

        case Opcode is

            when OP_RTYPE =>              -- add, sub, and, or, slt, nor
                RegDst   <= '1';
                RegWrite <= '1';
                ALUOp    <= "10";         -- ALU control looks at funct

            when OP_LW =>                 -- lw rt, imm(rs)
                ALUSrc   <= '1';
                MemtoReg <= '1';
                RegWrite <= '1';
                MemRead  <= '1';
                ALUOp    <= "00";

            when OP_SW =>                 -- sw rt, imm(rs)
                ALUSrc   <= '1';
                MemWrite <= '1';
                ALUOp    <= "00";

            when OP_BEQ =>                -- beq rs, rt, label
                Branch   <= '1';
                BrType   <= "001";
                ALUOp    <= "01";         -- SUB

            when OP_J =>                  -- j target
                Jump     <= '1';

            when OP_ADDI =>               -- addi rt, rs, imm
                ALUSrc   <= '1';
                RegWrite <= '1';
                ALUOp    <= "00";

            ------------------------------------------------------------ BONUS
            when OP_BLT =>                -- blt rs, rt, label : branch if rs <  rt (signed)
                Branch <= '1'; BrType <= "010"; ALUOp <= "01";
            when OP_BLE =>                -- ble rs, rt, label : branch if rs <= rt
                Branch <= '1'; BrType <= "011"; ALUOp <= "01";
            when OP_BGT =>                -- bgt rs, rt, label : branch if rs >  rt
                Branch <= '1'; BrType <= "100"; ALUOp <= "01";
            when OP_BGE =>                -- bge rs, rt, label : branch if rs >= rt
                Branch <= '1'; BrType <= "101"; ALUOp <= "01";

            when OP_JALR =>               -- jalr rd, rs : rd = PC+4 ; PC = rs
                JumpReg  <= '1';
                Link     <= '1';
                RegDst   <= '1';          -- link register = rd
                RegWrite <= '1';

            when OP_JM =>                 -- jm imm(rs) : PC = MEM[rs + imm]
                JumpMem  <= '1';
                MemRead  <= '1';
                ALUSrc   <= '1';
                ALUOp    <= "00";

            when OP_JALM =>               -- jalm rt, imm(rs) : rt = PC+4 ; PC = MEM[rs + imm]
                JumpMem  <= '1';
                MemRead  <= '1';
                ALUSrc   <= '1';
                ALUOp    <= "00";
                Link     <= '1';
                RegWrite <= '1';          -- RegDst = 0 -> link register = rt

            when others =>
                null;
        end case;
    end process;

end Behavioral;
