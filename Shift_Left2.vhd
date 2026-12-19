library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Branch path: 32 bits in, 32 bits out (the two low bits become "00")
entity Shift_Left2 is
    port (
        data_in  : in  std_logic_vector(31 downto 0);
        data_out : out std_logic_vector(31 downto 0)
    );
end Shift_Left2;

architecture Behavioral of Shift_Left2 is
begin
    data_out <= data_in(29 downto 0) & "00";
end Behavioral;
