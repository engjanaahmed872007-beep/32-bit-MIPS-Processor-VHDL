-- ALU.vhd: 32-bit ALU (Lab 3 style: one adder does both ADD and SUB)
--   aluop   Function
--   0000    AND
--   0001    OR
--   0010    ADD
--   0110    SUB
--   0111    SLT (set if less than)
--   1100    NOR
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
  port ( data1   : in STD_LOGIC_VECTOR(31 downto 0);
         data2   : in STD_LOGIC_VECTOR(31 downto 0);
         aluop   : in STD_LOGIC_VECTOR(3 downto 0);
         dataout : out STD_LOGIC_VECTOR(31 downto 0);
         zflag   : out STD_LOGIC );
end ALU;

architecture synth of ALU is
  signal sub    : STD_LOGIC;                       -- 1 for SUB and SLT
  signal BB, S  : STD_LOGIC_VECTOR(31 downto 0);   -- BB = data2 or not data2
  signal Y      : STD_LOGIC_VECTOR(31 downto 0);   -- result
  signal C      : unsigned(31 downto 0);           -- carry in as a number
begin
  -- SUB and SLT need data1 - data2 = data1 + (not data2) + 1
  sub <= '1' when aluop = "0110" or aluop = "0111" else '0';
  BB  <= not data2 when sub = '1' else data2;
  C   <= (0 => sub, others => '0');  --makan bit 0 7ot fe sub   -- carry in
  S   <= std_logic_vector(unsigned(data1) + unsigned(BB) + C);

  Y <= data1 and data2 when aluop = "0000" else 
       data1 or data2  when aluop = "0001" else
       S               when aluop = "0010" or aluop = "0110" else
       data1 nor data2 when aluop = "1100" else
       (0 => S(31), others => '0') when aluop = "0111" else --makan bit 0 w 7ot feha S bit31 -- SLT
       (others => '0');                            -- unused codes

  dataout <= Y;
  zflag   <= '1' when Y = x"00000000" else '0';
end synth;
