Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_RegisterFile is
end tb_RegisterFile;

architecture sim of tb_RegisterFile is
    signal read_sel1, read_sel2, write_sel : std_logic_vector(4 downto 0) := (others => '0');
    signal write_ena : std_logic := '0';
    signal clk       : std_logic := '0';
    signal write_data, data1, data2 : std_logic_vector(31 downto 0) := (others => '0');

    constant clk_period : time := 100 ns;
begin
    uut: entity work.RegisterFile
        port map (read_sel1, read_sel2, write_sel, write_ena, clk,
                  write_data, data1, data2);

    clk_process: process
    begin
        for i in 1 to 8 loop          -- 8 clock cycles
            clk <= '0'; wait for clk_period/2;
            clk <= '1'; wait for clk_period/2;
        end loop;
        wait;                         -- stop the clock
    end process;

    stim_proc: process
    begin
        -- write 5 into $2
        write_sel <= "00010"; write_data <= x"00000005"; write_ena <= '1';
        wait for clk_period;
        -- write 12 into $3
        write_sel <= "00011"; write_data <= x"0000000C";
        wait for clk_period;
        -- try writing into $0 (must stay 0)
        write_sel <= "00000"; write_data <= x"FFFFFFFF";
        wait for clk_period;
        write_ena <= '0';
        -- read $2 and $3 together
        read_sel1 <= "00010"; read_sel2 <= "00011";
        wait for clk_period;
        -- read $0 and $2
        read_sel1 <= "00000"; read_sel2 <= "00010";
        wait for clk_period;
        wait;
    end process;
end sim;