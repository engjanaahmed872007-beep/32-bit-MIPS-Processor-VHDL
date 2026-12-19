library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Jump path: 26 bits in, 28 bits out (the two low bits become "00")
entity ShiftLeft2Jump is
    port (
        data_in  : in  std_logic_vector(25 downto 0);
        data_out : out std_logic_vector(27 downto 0)
    );
end ShiftLeft2Jump;

architecture Behavioral of ShiftLeft2Jump is
begin
    data_out <= data_in & "00";
end Behavioral;
