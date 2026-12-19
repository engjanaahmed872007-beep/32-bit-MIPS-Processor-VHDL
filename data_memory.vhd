Library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity data_memory is
    port (
        clk        : in  STD_LOGIC;
        MemWrite   : in  STD_LOGIC;
        MemRead    : in  STD_LOGIC;
        address    : in  STD_LOGIC_VECTOR(31 downto 0);
        write_data : in  STD_LOGIC_VECTOR(31 downto 0);
        read_data  : out STD_LOGIC_VECTOR(31 downto 0)
    );
end data_memory;

architecture behavioral of data_memory is
    type ram_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal ram : ram_type := (others => (others => '0'));
begin -- ben4eel el LSB 2 bits (bey7adedo el byte el gowa el word)
    process (clk)
    begin
        if rising_edge(clk) then
            if MemWrite = '1' then
                ram(to_integer(unsigned(address(7 downto 2)))) <= write_data;
            end if; --hena e7na 3ayzeen el word nafsaha me4 el byte so ignore LSB 2 bits
        end if;
    end process;

    read_data <= ram(to_integer(unsigned(address(7 downto 2))))
                 when MemRead = '1' else (others => '0');
end behavioral;
