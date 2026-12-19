
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity instr_memory is
    generic ( PROG : integer := 0 );
    port ( addr  : in  STD_LOGIC_VECTOR(31 downto 0);
           instr : out STD_LOGIC_VECTOR(31 downto 0) );
end instr_memory;

architecture behavioral of instr_memory is
    type rom_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    -- PROG = 0 : project test program (expects 7 written to address 84)
    constant ROM_MAIN : rom_type := (
             0 => x"20020005",   -- 0x00: addi $2, $0, 5
             1 => x"2003000C",   -- 0x04: addi $3, $0, 12
             2 => x"2067FFF7",   -- 0x08: addi $7, $3, -9
             3 => x"00E22025",   -- 0x0c: or   $4, $7, $2
             4 => x"00642824",   -- 0x10: and  $5, $3, $4
             5 => x"00A42820",   -- 0x14: add  $5, $5, $4
             6 => x"10A7000A",   -- 0x18: beq  $5, $7, end
             7 => x"0064202A",   -- 0x1c: slt  $4, $3, $4
             8 => x"10800001",   -- 0x20: beq  $4, $0, around
             9 => x"20050000",   -- 0x24: addi $5, $0, 0
            10 => x"00E2202A",   -- 0x28: slt  $4, $7, $2
            11 => x"00853820",   -- 0x2c: add  $7, $4, $5
            12 => x"00E23822",   -- 0x30: sub  $7, $7, $2
            13 => x"AC670044",   -- 0x34: sw   $7, 68($3)
            14 => x"8C020050",   -- 0x38: lw   $2, 80($0)
            15 => x"08000011",   -- 0x3c: j    end
            16 => x"20020001",   -- 0x40: addi $2, $0, 1
            17 => x"AC020054",   -- 0x44: sw   $2, 84($0)
            others => x"00000000");

    -- PROG = 1 : bonus test program
    constant ROM_BONUS : rom_type := (
             0 => x"20010003",   -- 0x00: addi $1, $0, 3
             1 => x"20020005",   -- 0x04: addi $2, $0, 5
             2 => x"50220001",   -- 0x08: blt  $1, $2, b1
             3 => x"08000031",   -- 0x0c: j    bad
             4 => x"5822002C",   -- 0x10: bgt  $1, $2, bad
             5 => x"54220001",   -- 0x14: ble  $1, $2, b2
             6 => x"08000031",   -- 0x18: j    bad
             7 => x"5C410001",   -- 0x1c: bge  $2, $1, b3
             8 => x"08000031",   -- 0x20: j    bad
             9 => x"5C210001",   -- 0x24: bge  $1, $1, b4
            10 => x"08000031",   -- 0x28: j    bad
            11 => x"54210001",   -- 0x2c: ble  $1, $1, b5
            12 => x"08000031",   -- 0x30: j    bad
            13 => x"58410001",   -- 0x34: bgt  $2, $1, b6
            14 => x"08000031",   -- 0x38: j    bad
            15 => x"50410021",   -- 0x3c: blt  $2, $1, bad
            16 => x"50210020",   -- 0x40: blt  $1, $1, bad
            17 => x"5821001F",   -- 0x44: bgt  $1, $1, bad
            18 => x"2008FFFC",   -- 0x48: addi $8, $0, -4
            19 => x"51010001",   -- 0x4c: blt  $8, $1, b7
            20 => x"08000031",   -- 0x50: j    bad
            21 => x"5901001B",   -- 0x54: bgt  $8, $1, bad
            22 => x"200A0001",   -- 0x58: addi $10, $0, 1
            23 => x"AC0A00C8",   -- 0x5c: sw   $10, 200($0)
            24 => x"AC020000",   -- 0x60: sw   $2, 0($0)
            25 => x"AC010004",   -- 0x64: sw   $1, 4($0)
            26 => x"200B0002",   -- 0x68: addi $11, $0, 2
            27 => x"200C0002",   -- 0x6c: addi $12, $0, 2
            28 => x"616C2000",   -- 0x70: lwr  $4, $11, $12
            29 => x"AC0400CC",   -- 0x74: sw   $4, 204($0)
            30 => x"200D0084",   -- 0x78: addi $13, $0, tgtA
            31 => x"65A07000",   -- 0x7c: jalr $14, $13
            32 => x"08000031",   -- 0x80: j    bad
            33 => x"AC0E00D0",   -- 0x84: sw   $14, 208($0)
            34 => x"200F009C",   -- 0x88: addi $15, $0, tgtB
            35 => x"AC0F0010",   -- 0x8c: sw   $15, 16($0)
            36 => x"20100004",   -- 0x90: addi $16, $0, 4
            37 => x"6A00000C",   -- 0x94: jm   12($16)
            38 => x"08000031",   -- 0x98: j    bad
            39 => x"20110001",   -- 0x9c: addi $17, $0, 1
            40 => x"AC1100D4",   -- 0xa0: sw   $17, 212($0)
            41 => x"201200B4",   -- 0xa4: addi $18, $0, tgtC
            42 => x"AC120018",   -- 0xa8: sw   $18, 24($0)
            43 => x"6C130018",   -- 0xac: jalm $19, 24($0)
            44 => x"08000031",   -- 0xb0: j    bad
            45 => x"AC1300D8",   -- 0xb4: sw   $19, 216($0)
            46 => x"20140055",   -- 0xb8: addi $20, $0, 85
            47 => x"AC1400DC",   -- 0xbc: sw   $20, 220($0)
            48 => x"08000030",   -- 0xc0: j    done
            49 => x"200900FF",   -- 0xc4: addi $9, $0, 255
            50 => x"AC0900FC",   -- 0xc8: sw   $9, 252($0)
            51 => x"08000031",   -- 0xcc: j    bad
            others => x"00000000");
begin
    instr <= ROM_MAIN (to_integer(unsigned(addr(7 downto 2)))) when PROG = 0 else
             ROM_BONUS(to_integer(unsigned(addr(7 downto 2))));
end behavioral;
