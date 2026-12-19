
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux2 is
  generic ( n : integer := 8 );
  port ( I0, I1 : in STD_LOGIC_VECTOR(n-1 downto 0);
         S      : in STD_LOGIC;
         y      : out STD_LOGIC_VECTOR(n-1 downto 0) );
end Mux2;

architecture MuxArch of Mux2 is
begin
  y <= I1 when S = '1' else I0;
end MuxArch;
