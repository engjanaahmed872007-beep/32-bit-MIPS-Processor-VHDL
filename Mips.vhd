----------------------------------------------------------------------------
-- Mips.vhd : the MIPS processor core = datapath + control (single cycle).
-- It does NOT contain the memories: it only has the ports to talk to them.
--   pcaddr     -> address for the instruction memory
--   instr      <- instruction coming from the instruction memory
--   aluout     -> data memory address
--   writedata  -> data memory write data (sw)
--   readdata   <- data memory read data (lw, lwr, jm, jalm)
--   memwrite / memread -> data memory control
-- Parts marked "BONUS" are the extra hardware for the bonus instructions.
----------------------------------------------------------------------------
Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.MIPS_Package.all;

entity Mips is
    port (
        clk, reset : in  STD_LOGIC;
        pcaddr     : out STD_LOGIC_VECTOR(31 downto 0);
        instr      : in  STD_LOGIC_VECTOR(31 downto 0);
        memwrite   : out STD_LOGIC;
        memread    : out STD_LOGIC;
        aluout     : out STD_LOGIC_VECTOR(31 downto 0);
        writedata  : out STD_LOGIC_VECTOR(31 downto 0);
        readdata   : in  STD_LOGIC_VECTOR(31 downto 0)
    );
end Mips;

architecture Structural of Mips is
    ----------------------------------------------------------- control signals
    signal RegDst, Jump, Branch, MemRead_c, MemtoReg, MemWrite_c, ALUSrc, RegWrite : STD_LOGIC;
    signal JumpReg, JumpMem, Link : STD_LOGIC;                     -- BONUS
    signal BrType     : STD_LOGIC_VECTOR(2 downto 0);              -- BONUS
    signal ALUOp      : STD_LOGIC_VECTOR(1 downto 0);
    signal alu_ctrl   : STD_LOGIC_VECTOR(3 downto 0);

    ----------------------------------------------------------- data signals
    signal four                                 : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_cur, pc_next, pc_plus4            : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_branch_sel, pc_jump_sel, pc_jr_sel: STD_LOGIC_VECTOR(31 downto 0);
    signal signimm, signimm_sh, branch_target   : STD_LOGIC_VECTOR(31 downto 0);
    signal jump_low28                           : STD_LOGIC_VECTOR(27 downto 0);
    signal jump_target                          : STD_LOGIC_VECTOR(31 downto 0);
    signal rd1, rd2, srcb                       : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout_s, result, regwdata           : STD_LOGIC_VECTOR(31 downto 0);
    signal wreg                                 : STD_LOGIC_VECTOR(4 downto 0);
    signal zero_s, regwrite_en                  : STD_LOGIC;
    signal mem_wr, mem_rd                       : STD_LOGIC;
    signal take_branch, br_cond, lt, ovf        : STD_LOGIC;
begin
    --------------------------------------------------------------- control
    ctrl : Control
        port map (Opcode => instr(31 downto 26),
                  RegDst => RegDst, Jump => Jump, Branch => Branch, MemRead => MemRead_c,
                  MemtoReg => MemtoReg, ALUOp => ALUOp, MemWrite => MemWrite_c,
                  ALUSrc => ALUSrc, RegWrite => RegWrite,
                  BrType => BrType, JumpReg => JumpReg, JumpMem => JumpMem, Link => Link);

    aluctrl : ALU_Control
        port map (ALUOp => ALUOp, Funct => instr(5 downto 0), ALUOperation => alu_ctrl);

    --------------------------------------------------------------- next PC
    four <= x"00000004";
    pcreg   : PC          port map (clk => clk, reset => reset, pc_in => pc_next, pc_out => pc_cur);
    pcadd4  : adder       port map (a => pc_cur, b => four, y => pc_plus4);

    immext  : SignExtend  port map (a => instr(15 downto 0), y => signimm);
    brshift : Shift_Left2 port map (data_in => signimm, data_out => signimm_sh);
    bradd   : adder       port map (a => pc_plus4, b => signimm_sh, y => branch_target);

    -- BONUS: branch condition. rs - rt is on aluout; signed "less than" is
    -- sign(result) xor overflow, so it is also right for large operands.
    ovf <= (rd1(31) xor rd2(31)) and (rd1(31) xor aluout_s(31));
    lt  <= aluout_s(31) xor ovf;
    with BrType select
        br_cond <= zero_s                    when "001",   -- beq : rs == rt
                   lt                        when "010",   -- blt : rs <  rt
                   lt or zero_s              when "011",   -- ble : rs <= rt
                   (not lt) and (not zero_s) when "100",   -- bgt : rs >  rt
                   not lt                    when "101",   -- bge : rs >= rt
                   '0'                       when others;
    take_branch <= Branch and br_cond;

    brmux   : Mux2 generic map (n => 32)
                   port map (I0 => pc_plus4, I1 => branch_target, S => take_branch, y => pc_branch_sel);

    jlshift : ShiftLeft2Jump port map (data_in => instr(25 downto 0), data_out => jump_low28);
    jump_target <= pc_plus4(31 downto 28) & jump_low28;
    jmux    : Mux2 generic map (n => 32)
                   port map (I0 => pc_branch_sel, I1 => jump_target, S => Jump, y => pc_jump_sel);

    -- BONUS: jump to register (jalr) and jump to memory word (jm, jalm)
    jrmux   : Mux2 generic map (n => 32)
                   port map (I0 => pc_jump_sel, I1 => rd1, S => JumpReg, y => pc_jr_sel);
    jmmux   : Mux2 generic map (n => 32)
                   port map (I0 => pc_jr_sel, I1 => readdata, S => JumpMem, y => pc_next);

    --------------------------------------------------------------- register file
    wregmux : Mux2 generic map (n => 5)
                   port map (I0 => instr(20 downto 16), I1 => instr(15 downto 11), S => RegDst, y => wreg);

    -- nothing is written while reset = '1'
    regwrite_en <= RegWrite and (not reset);

    rf : RegisterFile
        port map (read_sel1  => instr(25 downto 21),
                  read_sel2  => instr(20 downto 16),
                  write_sel  => wreg,
                  write_ena  => regwrite_en,
                  clk        => clk,
                  write_data => regwdata,
                  data1      => rd1,
                  data2      => rd2);

    --------------------------------------------------------------- ALU
    srcbmux : Mux2 generic map (n => 32)
                   port map (I0 => rd2, I1 => signimm, S => ALUSrc, y => srcb);

    alu0 : ALU
        port map (data1 => rd1, data2 => srcb, aluop => alu_ctrl,
                  dataout => aluout_s, zflag => zero_s);

    --------------------------------------------------------------- data memory control
    -- no store / load while reset is held
    mem_wr <= MemWrite_c and (not reset);
    mem_rd <= MemRead_c  and (not reset);

    --------------------------------------------------------------- write back
    wbmux   : Mux2 generic map (n => 32)
                   port map (I0 => aluout_s, I1 => readdata, S => MemtoReg, y => result);
    -- BONUS: link instructions (jalr, jalm) write PC+4 instead
    linkmux : Mux2 generic map (n => 32)
                   port map (I0 => result, I1 => pc_plus4, S => Link, y => regwdata);

    --------------------------------------------------------------- outputs
    pcaddr    <= pc_cur;
    aluout    <= aluout_s;
    writedata <= rd2;
    memwrite  <= mem_wr;
    memread   <= mem_rd;
end Structural;
