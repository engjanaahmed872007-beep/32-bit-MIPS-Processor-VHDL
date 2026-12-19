library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SignExtend is
  port ( a : in STD_LOGIC_VECTOR(15 downto 0);
         y : out STD_LOGIC_VECTOR(31 downto 0) );
end SignExtend;

architecture Behavioral of SignExtend is
begin
  y <= x"0000" & a when a(15) = '0' else --the sign of the number depends on bit 15
       x"FFFF" & a;
end Behavioral;
