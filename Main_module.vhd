----------------------------------------------------------------------------
-- Main_module.vhd : top level = Mips core + instruction memory + data memory
--
-- Generic PROG selects the program stored in the instruction memory:
--   0 = project test program (add, sub, and, or, slt, addi, lw, sw, beq, j)
--   1 = bonus test program   (lwr, blt/ble/bgt/bge, jalr, jm, jalm)
-- If successful, program 0 writes the value 7 to address 84.
----------------------------------------------------------------------------
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.MIPS_Package.all;

entity Main_module is
    generic ( PROG : integer := 0 );
    port (
        CLK, RST            : in  STD_LOGIC;
        Writedata, dataadr  : out STD_LOGIC_VECTOR(31 downto 0);
        memwrite            : out STD_LOGIC
    );
end Main_module;

architecture Structural of Main_module is
    signal pc_s, instr_s, readdata_s, aluout_s, wd_s : STD_LOGIC_VECTOR(31 downto 0);
    signal mw_s, mr_s                                : STD_LOGIC;
begin
    cpu  : Mips
        port map (clk => CLK, reset => RST, pcaddr => pc_s, instr => instr_s,
                  memwrite => mw_s, memread => mr_s, aluout => aluout_s,
                  writedata => wd_s, readdata => readdata_s);

    imem : instr_memory generic map (PROG => PROG)
                        port map (addr => pc_s, instr => instr_s);

    dmem : data_memory
        port map (clk => CLK, MemWrite => mw_s, MemRead => mr_s,
                  address => aluout_s, write_data => wd_s, read_data => readdata_s);

    Writedata <= wd_s;
    dataadr   <= aluout_s;
    memwrite  <= mw_s;
end Structural;
