----------------------------------------------------------------------------
-- MIPS_Package.vhd : component library of the whole MIPS processor.
-- One component declaration for EVERY block inside the processor.
-- Mips.vhd and Main_module.vhd do "use work.MIPS_Package.all" and instantiate them.
-- Compile this file FIRST (then the other files, Mips and Main_module last).
----------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package MIPS_Package is

  -- 32 x 32-bit register file: 2 asynchronous read ports, 1 clocked write port
  component RegisterFile is
    port ( read_sel1  : in  STD_LOGIC_VECTOR(4 downto 0);
           read_sel2  : in  STD_LOGIC_VECTOR(4 downto 0);
           write_sel  : in  STD_LOGIC_VECTOR(4 downto 0);
           write_ena  : in  STD_LOGIC;
           clk        : in  STD_LOGIC;
           write_data : in  STD_LOGIC_VECTOR(31 downto 0);
           data1      : out STD_LOGIC_VECTOR(31 downto 0);
           data2      : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- 32-bit ALU: AND 0000, OR 0001, ADD 0010, SUB 0110, SLT 0111, NOR 1100
  component ALU is
    port ( data1   : in  STD_LOGIC_VECTOR(31 downto 0);
           data2   : in  STD_LOGIC_VECTOR(31 downto 0);
           aluop   : in  STD_LOGIC_VECTOR(3 downto 0);
           dataout : out STD_LOGIC_VECTOR(31 downto 0);
           zflag   : out STD_LOGIC );
  end component;

  -- ALU / LWR control: ALUOp (from Control) + funct field -> ALU operation code
  -- and the LWR flag (1 for lwr; ORed with MemRead and MemtoReg in the datapath)
  component ALU_Control is
    port ( ALUOp        : in  STD_LOGIC_VECTOR(1 downto 0);
           Funct        : in  STD_LOGIC_VECTOR(5 downto 0);
           ALUOperation : out STD_LOGIC_VECTOR(3 downto 0);
           LWR          : out STD_LOGIC );
  end component;

  -- Main control unit (opcode decoder), includes the BONUS control outputs
  -- (lwr is not decoded here: it is an R-type handled by ALU_Control)
  component Control is
    port ( Opcode   : in  STD_LOGIC_VECTOR(5 downto 0);
           RegDst   : out STD_LOGIC;
           Jump     : out STD_LOGIC;
           Branch   : out STD_LOGIC;
           MemRead  : out STD_LOGIC;
           MemtoReg : out STD_LOGIC;
           ALUOp    : out STD_LOGIC_VECTOR(1 downto 0);
           MemWrite : out STD_LOGIC;
           ALUSrc   : out STD_LOGIC;
           RegWrite : out STD_LOGIC;
           -- bonus
           BrType   : out STD_LOGIC_VECTOR(2 downto 0);
           JumpReg  : out STD_LOGIC;
           JumpMem  : out STD_LOGIC;
           Link     : out STD_LOGIC );
  end component;

  -- n-bit 2-to-1 multiplexer (S = '1' selects I1)
  component Mux2 is
    generic ( n : integer := 8 );
    port ( I0, I1 : in  STD_LOGIC_VECTOR(n-1 downto 0);
           S      : in  STD_LOGIC;
           y      : out STD_LOGIC_VECTOR(n-1 downto 0) );
  end component;

  -- 16 -> 32 bit sign extension
  component SignExtend is
    port ( a : in  STD_LOGIC_VECTOR(15 downto 0);
           y : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- 32-bit adder (PC+4 and branch target)
  component adder is
    port ( a : in  STD_LOGIC_VECTOR(31 downto 0);
           b : in  STD_LOGIC_VECTOR(31 downto 0);
           y : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- Program counter with asynchronous reset
  component PC is
    port ( clk    : in  STD_LOGIC;
           reset  : in  STD_LOGIC;
           pc_in  : in  STD_LOGIC_VECTOR(31 downto 0);
           pc_out : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- Shift left 2, branch path (32 -> 32)
  component Shift_Left2 is
    port ( data_in  : in  STD_LOGIC_VECTOR(31 downto 0);
           data_out : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- Shift left 2, jump path (26 -> 28)
  component ShiftLeft2Jump is
    port ( data_in  : in  STD_LOGIC_VECTOR(25 downto 0);
           data_out : out STD_LOGIC_VECTOR(27 downto 0) );
  end component;

  -- Instruction memory (ROM). PROG = 0: project test program, 1: bonus program
  component instr_memory is
    generic ( PROG : integer := 0 );
    port ( addr  : in  STD_LOGIC_VECTOR(31 downto 0);
           instr : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- Data memory (RAM)
  component data_memory is
    port ( clk        : in  STD_LOGIC;
           MemWrite   : in  STD_LOGIC;
           MemRead    : in  STD_LOGIC;
           address    : in  STD_LOGIC_VECTOR(31 downto 0);
           write_data : in  STD_LOGIC_VECTOR(31 downto 0);
           read_data  : out STD_LOGIC_VECTOR(31 downto 0) );
  end component;

  -- The MIPS core (datapath + control). Memories are outside of it.
  component Mips is
    port ( clk, reset : in  STD_LOGIC;
           pcaddr     : out STD_LOGIC_VECTOR(31 downto 0);
           instr      : in  STD_LOGIC_VECTOR(31 downto 0);
           memwrite   : out STD_LOGIC;
           memread    : out STD_LOGIC;
           aluout     : out STD_LOGIC_VECTOR(31 downto 0);
           writedata  : out STD_LOGIC_VECTOR(31 downto 0);
           readdata   : in  STD_LOGIC_VECTOR(31 downto 0) );
  end component;

end MIPS_Package;
