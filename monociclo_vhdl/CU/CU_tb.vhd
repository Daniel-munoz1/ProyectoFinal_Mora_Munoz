
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CU_tb is
end entity CU_tb;

architecture testbench of CU_tb is

    signal Opcode    : std_logic_vector(6 downto 0)
        := (others => '0');
    signal Function3 : std_logic_vector(2 downto 0)
        := (others => '0');
    signal Function7 : std_logic_vector(6 downto 0)
        := (others => '0');

    signal ImmSrc      : std_logic_vector(2 downto 0);
    signal ALUASrc     : std_logic;
    signal ALUBSrc     : std_logic;
    signal RUWr        : std_logic;
    signal BrOp        : std_logic_vector(4 downto 0);
    signal ALUOp       : std_logic_vector(3 downto 0);
    signal DMWr        : std_logic;
    signal DMCtrl      : std_logic_vector(2 downto 0);
    signal RUDataWrSrc : std_logic_vector(1 downto 0);

begin

    uut: entity work.CU
        port map (
            Opcode      => Opcode,
            Function3   => Function3,
            Function7   => Function7,
            ImmSrc      => ImmSrc,
            ALUASrc     => ALUASrc,
            ALUBSrc     => ALUBSrc,
            RUWr        => RUWr,
            BrOp        => BrOp,
            ALUOp       => ALUOp,
            DMWr        => DMWr,
            DMCtrl      => DMCtrl,
            RUDataWrSrc => RUDataWrSrc
        );

    stim_proc: process

        procedure probar(
            nombre  : string;
            op      : std_logic_vector(6 downto 0);
            f3      : std_logic_vector(2 downto 0);
            f7      : std_logic_vector(6 downto 0);
            alu     : std_logic_vector(3 downto 0);
            imm     : std_logic_vector(2 downto 0) := "000";
            srca    : std_logic := '0';
            srcb    : std_logic := '0';
            ruw     : std_logic := '0';
            br      : std_logic_vector(4 downto 0) := "00000";
            dmw     : std_logic := '0';
            dmc     : std_logic_vector(2 downto 0) := "000";
            wb      : std_logic_vector(1 downto 0) := "00"
        ) is
        begin

            Opcode    <= op;
            Function3 <= f3;
            Function7 <= f7;

            wait for 10 ns;

            assert ALUOp = alu
                report nombre & ": error ALUOp"
                severity failure;

            assert ImmSrc = imm
                report nombre & ": error ImmSrc"
                severity failure;

            assert ALUASrc = srca
                report nombre & ": error ALUASrc"
                severity failure;

            assert ALUBSrc = srcb
                report nombre & ": error ALUBSrc"
                severity failure;

            assert RUWr = ruw
                report nombre & ": error RUWr"
                severity failure;

            assert BrOp = br
                report nombre & ": error BrOp"
                severity failure;

            assert DMWr = dmw
                report nombre & ": error DMWr"
                severity failure;

            assert DMCtrl = dmc
                report nombre & ": error DMCtrl"
                severity failure;

            assert RUDataWrSrc = wb
                report nombre & ": error RUDataWrSrc"
                severity failure;

        end procedure;

    begin

        -- ==========================================
        -- TIPO R: 10 pruebas
        -- ==========================================

        probar("ADD", "0110011", "000",
               "0000000", "0000", ruw => '1');

        probar("SUB", "0110011", "000",
               "0100000", "1000", ruw => '1');

        probar("SLL", "0110011", "001",
               "0000000", "0001", ruw => '1');

        probar("SLT", "0110011", "010",
               "0000000", "0010", ruw => '1');

        probar("SLTU", "0110011", "011",
               "0000000", "0011", ruw => '1');

        probar("XOR", "0110011", "100",
               "0000000", "0100", ruw => '1');

        probar("SRL", "0110011", "101",
               "0000000", "0101", ruw => '1');

        probar("SRA", "0110011", "101",
               "0100000", "1101", ruw => '1');

        probar("OR", "0110011", "110",
               "0000000", "0110", ruw => '1');

        probar("AND", "0110011", "111",
               "0000000", "0111", ruw => '1');

        -- ==========================================
        -- TIPO I: 10 pruebas
        -- ==========================================

        probar("ADDI positivo", "0010011", "000",
               "0000000", "0000",
               srcb => '1', ruw => '1');

        probar("ADDI negativo", "0010011", "000",
               "1111111", "0000",
               srcb => '1', ruw => '1');

        probar("SLLI", "0010011", "001",
               "0000000", "0001",
               srcb => '1', ruw => '1');

        probar("SLTI", "0010011", "010",
               "1111111", "0010",
               srcb => '1', ruw => '1');

        probar("SLTIU", "0010011", "011",
               "1111111", "0011",
               srcb => '1', ruw => '1');

        probar("XORI", "0010011", "100",
               "1111111", "0100",
               srcb => '1', ruw => '1');

        probar("SRLI", "0010011", "101",
               "0000000", "0101",
               srcb => '1', ruw => '1');

        probar("SRAI", "0010011", "101",
               "0100000", "1101",
               srcb => '1', ruw => '1');

        probar("ORI", "0010011", "110",
               "1111111", "0110",
               srcb => '1', ruw => '1');

        probar("ANDI", "0010011", "111",
               "1111111", "0111",
               srcb => '1', ruw => '1');

        -- ==========================================
        -- LOAD: 5 pruebas
        -- ==========================================

        probar("LB", "0000011", "000",
               "0000000", "0000",
               srcb => '1', ruw => '1',
               dmc => "000", wb => "01");

        probar("LH", "0000011", "001",
               "0000000", "0000",
               srcb => '1', ruw => '1',
               dmc => "001", wb => "01");

        probar("LW", "0000011", "010",
               "0000000", "0000",
               srcb => '1', ruw => '1',
               dmc => "010", wb => "01");

        probar("LBU", "0000011", "100",
               "0000000", "0000",
               srcb => '1', ruw => '1',
               dmc => "100", wb => "01");

        probar("LHU", "0000011", "101",
               "0000000", "0000",
               srcb => '1', ruw => '1',
               dmc => "101", wb => "01");

        -- ==========================================
        -- STORE: 3 pruebas
        -- ==========================================

        probar("SB", "0100011", "000",
               "0000000", "0000",
               imm => "001", srcb => '1',
               dmw => '1', dmc => "000");

        probar("SH", "0100011", "001",
               "0000000", "0000",
               imm => "001", srcb => '1',
               dmw => '1', dmc => "001");

        probar("SW", "0100011", "010",
               "0000000", "0000",
               imm => "001", srcb => '1',
               dmw => '1', dmc => "010");

        -- ==========================================
        -- BRANCH: 6 pruebas
        -- ==========================================

        probar("BEQ", "1100011", "000",
               "0000000", "0000",
               imm => "010", srca => '1',
               srcb => '1', br => "01000");

        probar("BNE", "1100011", "001",
               "0000000", "0000",
               imm => "010", srca => '1',
               srcb => '1', br => "01001");

        probar("BLT", "1100011", "100",
               "0000000", "0000",
               imm => "010", srca => '1',
               srcb => '1', br => "01100");

        probar("BGE", "1100011", "101",
               "0000000", "0000",
               imm => "010", srca => '1',
               srcb => '1', br => "01101");

        probar("BLTU", "1100011", "110",
               "0000000", "0000",
               imm => "010", srca => '1',
               srcb => '1', br => "01110");

        probar("BGEU", "1100011", "111",
               "0000000", "0000",
               imm => "010", srca => '1',
               srcb => '1', br => "01111");

        -- ==========================================
        -- JAL, LUI y opcode desconocido
        -- ==========================================

        probar("JAL", "1101111", "000",
               "0000000", "0000",
               imm => "100", srca => '1',
               srcb => '1', ruw => '1',
               br => "11111", wb => "10");

        probar("LUI", "0110111", "111",
               "1111111", "0000",
               imm => "011", srcb => '1',
               ruw => '1');

        probar("Opcode desconocido", "1111111", "111",
               "1111111", "0000");

        report "CU: las 37 pruebas finalizaron correctamente"
            severity note;

        wait;

    end process;

end architecture testbench;
