-- instruction lwr (R-type format, opcode 000000):
--     lwr rd, rs, rt      rd = MEM[rs + rt]
--   The main Control sees an ordinary R-type (RegDst = 1, RegWrite = 1,
--   ALUSrc = 0, ALUOp = 10).  Here the funct field FUNCT_LWR makes the ALU
--   ADD (rs + rt = memory address) and raises LWR, which forces
--   MemRead = 1 and MemtoReg = 1 through the two OR gates.
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALU_Control is
    port (
        ALUOp        : in  STD_LOGIC_VECTOR(1 downto 0);  -- from Control unit
        Funct        : in  STD_LOGIC_VECTOR(5 downto 0);  -- Instruction[5-0]
        ALUOperation : out STD_LOGIC_VECTOR(3 downto 0);  -- to ALU
        LWR          : out STD_LOGIC                      -- 1: instruction is lwr
    );
end ALU_Control;

architecture Behavioral of ALU_Control is
    
begin

    process (ALUOp, Funct)
    begin
        LWR <= '0';                               -- default: not a lwr

        case ALUOp is

            when "00" =>                      -- lw / sw / addi : ADD
                ALUOperation <= "0010";

            when "01" =>                      -- beq and the other branches : SUB
                ALUOperation <= "0110";

            when "10" =>                      -- R-type : decode funct field
                case Funct is
                    when "100000" => ALUOperation <= "0010";  -- add
                    when "100010" => ALUOperation <= "0110";  -- sub
                    when "100100" => ALUOperation <= "0000";  -- and
                    when "100101" => ALUOperation <= "0001";  -- or
                    when "100111" => ALUOperation <= "1100";  -- nor
                    when "101010" => ALUOperation <= "0111";  -- slt
                    when "101000" =>                          -- lwr (bonus)
                        ALUOperation <= "0010";               -- ADD rs + rt = address
                        LWR          <= '1';                  -- force MemRead / MemtoReg
                    when others   => ALUOperation <= "0000";  -- unsupported funct
                end case;

            when others =>                    -- "11" is not used
                ALUOperation <= "0000";
        end case;
    end process;

end Behavioral;
